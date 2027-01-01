import 'package:flutter_test/flutter_test.dart';
import 'package:notesy/data/account.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  test('absent configuration keeps device mode available', () async {
    expect(await SupabaseAccounts.configure(url: '', key: ''), isNull);
  });
  test(
    'reject partial configuration and invalid endpoints before connecting',
    () async {
      for (final url in [
        'https:',
        'https://user@host',
        'http://localhost',
        'https://example.com?query',
      ]) {
        await expectLater(
          SupabaseAccounts.configure(
            url: url,
            key: 'sb_publishable_${DateTime.now().microsecondsSinceEpoch}',
          ),
          throwsFormatException,
        );
      }
      await expectLater(
        SupabaseAccounts.configure(url: 'https://example.com', key: ''),
        throwsFormatException,
      );
    },
  );
  test(
    'error text distinguishes access, confirmation and connection failures',
    () {
      expect(
        authenticationMessage(
          const AuthException('Invalid login credentials', statusCode: '400'),
        ),
        contains('Incorrect email'),
      );
      expect(
        authenticationMessage(
          const AuthException('', code: 'email_not_confirmed'),
        ),
        contains('Confirm your email'),
      );
      expect(
        authenticationMessage(AuthRetryableFetchException()),
        contains('connection'),
      );
      expect(
        authenticationMessage(const AuthException('', statusCode: '429')),
        contains('Wait'),
      );
    },
  );
}
