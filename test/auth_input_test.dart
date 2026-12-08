import 'package:flutter_test/flutter_test.dart';
import 'package:unisigner_flutter/backend/auth_repository.dart';
import 'package:unisigner_flutter/backend/saved_phrase_repository.dart';

void main() {
  group('AuthInput.validateEmail', () {
    test('accepts and later normalizes a surrounding-whitespace email', () {
      expect(
        () => AuthInput.validateEmail('  user@example.com  '),
        returnsNormally,
      );
    });

    test('rejects missing or misplaced email separators', () {
      for (final email in [
        '',
        'user',
        '@example.com',
        'user@',
        'two words@example.com',
      ]) {
        expect(() => AuthInput.validateEmail(email), throwsFormatException);
      }
    });
  });

  group('AuthInput.validatePassword', () {
    test('accepts passwords with at least eight characters', () {
      expect(() => AuthInput.validatePassword('password'), returnsNormally);
    });

    test('rejects passwords shorter than eight characters', () {
      expect(() => AuthInput.validatePassword('short'), throwsFormatException);
    });
  });

  group('ProfileInput.validateDisplayName', () {
    test('trims valid names', () {
      expect(
        ProfileInput.validateDisplayName('  Ada Lovelace  '),
        'Ada Lovelace',
      );
    });

    test('rejects blank names and names longer than the database limit', () {
      expect(
        () => ProfileInput.validateDisplayName('   '),
        throwsFormatException,
      );
      expect(
        () => ProfileInput.validateDisplayName('a' * 81),
        throwsFormatException,
      );
    });

    test('accepts the maximum database name length', () {
      expect(ProfileInput.validateDisplayName('a' * 80), 'a' * 80);
    });
  });

  group('SavedPhraseInput', () {
    test('trims phrases and applies category defaults', () {
      expect(SavedPhraseInput.validatePhrase('  Hello  '), 'Hello');
      expect(SavedPhraseInput.normalizeCategory('  Greetings  '), 'Greetings');
      expect(SavedPhraseInput.normalizeCategory(' '), 'General');
    });

    test('enforces phrase and category size limits', () {
      expect(
        () => SavedPhraseInput.validatePhrase('  '),
        throwsFormatException,
      );
      expect(
        () => SavedPhraseInput.validatePhrase('x' * 1001),
        throwsFormatException,
      );
      expect(SavedPhraseInput.validatePhrase('x' * 1000), hasLength(1000));
      expect(
        () => SavedPhraseInput.normalizeCategory('x' * 101),
        throwsFormatException,
      );
      expect(SavedPhraseInput.normalizeCategory('x' * 100), hasLength(100));
    });
  });
}
