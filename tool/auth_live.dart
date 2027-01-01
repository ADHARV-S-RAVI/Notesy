// Opt-in integration check against a disposable, auto-confirming GoTrue instance.
// Only accepts the loopback GoTrue endpoint described in docs/AUTH.md.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:notesy/data/account.dart';
import 'package:shared_preferences_linux/shared_preferences_linux.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String generate() {
  final rng = Random.secure();
  return base64UrlEncode(List.generate(24, (_) => rng.nextInt(256)));
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferencesLinux.registerWith();
  test(
    'GoTrue registration, session recovery, logout, rejected login and offline failure',
    () async {
      final dataHome = Platform.environment['XDG_DATA_HOME'];
      if (dataHome == null || !dataHome.startsWith('/tmp/notesy-check-')) {
        fail('Set XDG_DATA_HOME to an isolated temporary directory first.');
      }
      final gateway = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final upstream = http.Client();
      final key = 'sb_publishable_${generate()}';
      final email = 'notesy-${generate().toLowerCase()}@example.com';
      final password = generate();
      final url = 'http://127.0.0.1:${gateway.port}';
      // Standalone GoTrue serves /signup etc directly. Route the SDK's standard
      // /auth/v1 prefix, enforcing a one-run API key. GoTrue handles all auth.
      gateway.listen((request) async {
        final response = request.response;
        if (request.headers.value('apikey') != key ||
            !request.uri.path.startsWith('/auth/v1/')) {
          response.statusCode = 403;
          await response.close();
          return;
        }
        final path = request.uri.path.substring('/auth/v1'.length);
        final target = Uri.http(
          '127.0.0.1:15499',
          path,
          request.uri.queryParameters,
        );
        final forwarded = http.Request(request.method, target);
        for (final name in [
          'authorization',
          'content-type',
          'x-supabase-api-version',
        ]) {
          final value = request.headers.value(name);
          if (value != null) forwarded.headers[name] = value;
        }
        forwarded.followRedirects = false;
        forwarded.bodyBytes = await request.fold<List<int>>(
          [],
          (data, bytes) => data..addAll(bytes),
        );
        final result = await upstream.send(forwarded);
        response.statusCode = result.statusCode;
        final apiVersion = result.headers['x-supabase-api-version'];
        if (apiVersion != null) {
          response.headers.set('x-supabase-api-version', apiVersion);
        }
        response.headers.contentType = ContentType.json;
        await response.addStream(result.stream);
        await response.close();
      });
      addTearDown(() async {
        await gateway.close(force: true);
        upstream.close();
        await Supabase.instance.dispose();
      });
      Future<SupabaseAccounts> initialize() async {
        final service = await Supabase.initialize(
          url: url,
          publishableKey: key,
          debug: false,
          authOptions: const FlutterAuthClientOptions(
            detectSessionInUri: false,
          ),
        );
        return SupabaseAccounts(service.client.auth);
      }

      Future<void> verifyDiskSession(String? id) async {
        // Supabase writes asynchronously. Wait for disk rather than trusting the
        // SharedPreferences in-process cache or a fixed delay.
        final file = File('$dataHome/flutter_tester/shared_preferences.json');
        for (int attempt = 0; attempt < 100; attempt++) {
          if (await file.exists()) {
            try {
              final values = jsonDecode(await file.readAsString()) as Map;
              final token = values['flutter.sb-127-auth-token'];
              if (id == null
                  ? token == null
                  : token is String && jsonDecode(token)['user']['id'] == id) {
                return;
              }
            } on FormatException {
              // A concurrent write may still be flushing.
            }
          }
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
        fail('The persisted session did not match the expected account state.');
      }

      var accounts = await initialize();
      expect(accounts.current, isNull);
      expect(
        await accounts.authenticate(email, password, register: true),
        isTrue,
      );
      final id = accounts.current!.id;
      expect(id, isNotEmpty);
      await accounts.signOut();
      expect(accounts.current, isNull);
      await expectLater(
        accounts.authenticate(email, generate(), register: false),
        throwsA(
          isA<AuthException>().having(
            authenticationMessage,
            'message',
            contains('Incorrect email'),
          ),
        ),
      );
      expect(accounts.current, isNull);
      expect(
        await accounts.authenticate(email, password, register: false),
        isTrue,
      );
      expect(accounts.current!.id, id);
      await verifyDiskSession(id);
      await Supabase.instance.dispose();
      accounts = await initialize();
      expect(accounts.current?.id, id);
      expect((await Supabase.instance.client.auth.getUser()).user!.id, id);
      await accounts.signOut();
      await verifyDiskSession(null);
      await Supabase.instance.dispose();
      accounts = await initialize();
      expect(accounts.current, isNull);
      await gateway.close(force: true);
      await expectLater(
        accounts.authenticate(email, password, register: false),
        throwsA(
          isA<AuthRetryableFetchException>().having(
            authenticationMessage,
            'message',
            contains('connection'),
          ),
        ),
      );
      expect(accounts.current, isNull);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
