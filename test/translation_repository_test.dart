import 'package:flutter_test/flutter_test.dart';
import 'package:unisigner_flutter/backend/translation_repository.dart';

void main() {
  group('UserPreferences.fromRow', () {
    test('uses privacy-preserving defaults when no row exists', () {
      final preferences = UserPreferences.fromRow(null);

      expect(preferences.darkMode, isFalse);
      expect(preferences.saveTranslationHistory, isFalse);
      expect(preferences.shareAnalytics, isFalse);
    });

    test('reads stored settings', () {
      final preferences = UserPreferences.fromRow({
        'dark_mode': true,
        'save_translation_history': true,
        'share_analytics': false,
      });

      expect(preferences.darkMode, isTrue);
      expect(preferences.saveTranslationHistory, isTrue);
      expect(preferences.shareAnalytics, isFalse);
    });

    test('uses false for missing or null fields', () {
      final preferences = UserPreferences.fromRow({'dark_mode': null});

      expect(preferences.darkMode, isFalse);
      expect(preferences.saveTranslationHistory, isFalse);
      expect(preferences.shareAnalytics, isFalse);
    });
  });

  group('TranslationHistoryInput.validateResult', () {
    test('trims and accepts valid text up to the database limit', () {
      expect(TranslationHistoryInput.validateResult('  Hello  '), 'Hello');
      expect(
        TranslationHistoryInput.validateResult('x' * 1000),
        hasLength(1000),
      );
    });

    test('rejects blank and over-limit text', () {
      expect(
        () => TranslationHistoryInput.validateResult('  '),
        throwsFormatException,
      );
      expect(
        () => TranslationHistoryInput.validateResult('x' * 1001),
        throwsFormatException,
      );
    });
  });
}
