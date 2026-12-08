import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/features/auth/domain/validators/auth_validators.dart';

void main() {
  group('name', () {
    test('accepts 2 to 40 characters after trimming', () {
      expect(AuthValidators.name('Al'), isNull);
      expect(AuthValidators.name('  Amira  '), isNull);
      expect(AuthValidators.name('a' * 40), isNull);
    });

    test('rejects fewer than 2 or more than 40 characters', () {
      expect(AuthValidators.name(' A '), isNotNull);
      expect(AuthValidators.name(''), isNotNull);
      expect(AuthValidators.name('a' * 41), isNotNull);
    });
  });

  group('email', () {
    test('accepts a valid email with spaces and uppercase', () {
      expect(AuthValidators.email('  Amira@Uni.EDU '), isNull);
    });

    test('rejects an empty or malformed email', () {
      expect(AuthValidators.email(''), 'Email is required');
      expect(AuthValidators.email('amira'), 'Enter a valid email');
      expect(AuthValidators.email('amira@uni'), 'Enter a valid email');
      expect(AuthValidators.email('a b@uni.edu'), 'Enter a valid email');
    });

    test('normalizeEmail trims and lowercases', () {
      expect(
        AuthValidators.normalizeEmail('  Amira@Uni.EDU '),
        'amira@uni.edu',
      );
    });
  });

  group('password', () {
    test('accepts 8 or more characters', () {
      expect(AuthValidators.password('12345678'), isNull);
    });

    test('rejects fewer than 8 characters', () {
      expect(
        AuthValidators.password('1234567'),
        'Password must be at least 8 characters',
      );
    });

    test('loginPassword only requires a value', () {
      expect(AuthValidators.loginPassword('x'), isNull);
      expect(AuthValidators.loginPassword(''), 'Password is required');
    });
  });

  group('confirmPassword', () {
    test('accepts a matching confirmation', () {
      expect(AuthValidators.confirmPassword('secret123', 'secret123'), isNull);
    });

    test('rejects a different confirmation', () {
      expect(
        AuthValidators.confirmPassword('secret123', 'secret124'),
        "Passwords don't match",
      );
    });
  });
}
