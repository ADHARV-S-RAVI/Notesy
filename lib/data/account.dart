import 'package:supabase_flutter/supabase_flutter.dart';

typedef Identity = ({String id, String email});

abstract interface class Accounts {
  Identity? get current;
  Stream<Identity?> get changes;
  Future<bool> authenticate(
    String email,
    String password, {
    required bool register,
  });
  Future<void> signOut();
}

class SupabaseAccounts implements Accounts {
  SupabaseAccounts(this._auth);
  final GoTrueClient _auth;

  static Future<Accounts?> configure({
    String url = const String.fromEnvironment('SUPABASE_URL'),
    String key = const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
  }) async {
    if (url.isEmpty && key.isEmpty) return null;
    final endpoint = Uri.tryParse(url);
    if (endpoint == null ||
        endpoint.scheme != 'https' ||
        endpoint.host.isEmpty ||
        endpoint.userInfo.isNotEmpty ||
        endpoint.hasQuery ||
        endpoint.hasFragment ||
        key.length <= 'sb_publishable_'.length ||
        !key.startsWith('sb_publishable_')) {
      throw const FormatException('Invalid Supabase configuration');
    }
    final service = await Supabase.initialize(
      url: url,
      publishableKey: key,
      debug: false,
    );
    return SupabaseAccounts(service.client.auth);
  }

  Identity? _identity(Session? session) => session == null
      ? null
      : (id: session.user.id, email: session.user.email ?? '');
  @override
  Identity? get current => _identity(_auth.currentSession);
  @override
  Stream<Identity?> get changes => _auth.onAuthStateChange
      .map((event) => _identity(event.session))
      .distinct();

  @override
  Future<bool> authenticate(
    String email,
    String password, {
    required bool register,
  }) async {
    final result = register
        ? await _auth.signUp(email: email, password: password)
        : await _auth.signInWithPassword(email: email, password: password);
    return result.session != null;
  }

  @override
  Future<void> signOut() => _auth.signOut(scope: SignOutScope.local);
}

String authenticationMessage(Object error) {
  if (error is AuthRetryableFetchException) {
    return 'Unable to reach the account service. Check your connection and retry.';
  }
  if (error is AuthException) {
    if (error.code == null &&
        error.statusCode == "400" &&
        error.message == "Invalid login credentials") {
      return "Incorrect email or password. Try again.";
    }
    if (error.statusCode == '429') {
      return 'Too many attempts. Wait a moment and try again.';
    }
    return switch (error.code) {
      'invalid_credentials' => 'Incorrect email or password. Try again.',
      'email_not_confirmed' => 'Confirm your email before signing in.',
      'weak_password' => 'Please choose a stronger password.',
      _ => 'Unable to authenticate. Check your details and retry.',
    };
  }
  return 'Unable to authenticate. Please try again.';
}
