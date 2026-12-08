import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unisigner_flutter/models/types.dart';
import 'package:unisigner_flutter/providers/app_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AppState', () {
    test('loads onboarding as incomplete by default and persists completion', () async {
      final state = await _newState();

      expect(state.hasCompletedOnboarding, isFalse);
      await state.completeOnboarding();
      expect(state.hasCompletedOnboarding, isTrue);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('unisigner_onboarding_completed'), isTrue);
      expect(prefs.getKeys(), {'unisigner_onboarding_completed'});

      final restoredState = await _newState();
      expect(restoredState.hasCompletedOnboarding, isTrue);
      restoredState.dispose();
      state.dispose();
    });

    test('notifies listeners when screen, theme, or language changes', () async {
      final state = await _newState();
      var notifications = 0;
      state.addListener(() => notifications++);

      state.setCurrentScreen(Screen.dictionary);
      state.setDarkMode(true);
      state.setSelectedLanguage(SignLanguage.psl);

      expect(state.currentScreen, Screen.dictionary);
      expect(state.darkMode, isTrue);
      expect(state.selectedLanguage, SignLanguage.psl);
      expect(notifications, 3);
      state.dispose();
    });

    test('accepts every declared screen as the current destination', () async {
      final state = await _newState();

      for (final screen in Screen.values) {
        state.setCurrentScreen(screen);
        expect(state.currentScreen, screen);
      }

      state.dispose();
    });

    test('adds newest messages first and increments translation count', () async {
      final state = await _newState();
      final initialCount = state.userStats.totalTranslations;
      final older = _message('older', 'Hello');
      final newer = _message('newer', 'Goodbye');
      var notifications = 0;
      state.addListener(() => notifications++);

      state.addMessage(older);
      state.addMessage(newer);

      expect(state.messages, [newer, older]);
      expect(state.userStats.totalTranslations, initialCount + 2);
      expect(notifications, 2);
      state.dispose();
    });

    test('toggles known phrase favorites and ignores unknown ids', () async {
      final state = await _newState();
      final phrase = state.savedPhrases.first;
      final wasFavorite = phrase.isFavorite;
      var notifications = 0;
      state.addListener(() => notifications++);

      state.toggleFavorite(phrase.id);
      expect(phrase.isFavorite, !wasFavorite);
      expect(notifications, 1);

      state.toggleFavorite('missing-id');
      expect(notifications, 1);
      state.dispose();
    });

    test('adds a phrase at the start and saves profile data', () async {
      final state = await _newState();
      final existingCount = state.savedPhrases.length;
      var notifications = 0;
      state.addListener(() => notifications++);

      state.addPhrase('Please call me', 'Requests');
      expect(state.savedPhrases, hasLength(existingCount + 1));
      expect(state.savedPhrases.first.phrase, 'Please call me');
      expect(state.savedPhrases.first.category, 'Requests');
      expect(state.savedPhrases.first.isFavorite, isFalse);

      final profile = ProfileData(name: 'Test Person', email: 'test@example.com', initials: 'TP');
      state.saveProfile(profile);
      expect(state.profileData, same(profile));
      expect(notifications, 2);
      state.dispose();
    });
  });
}

Message _message(String id, String translation) => Message(
      id: id,
      type: 'sign',
      content: 'gesture',
      translation: translation,
      timestamp: DateTime.utc(2026),
      mode: TranslationMode.deafToHearing,
      language: SignLanguage.psl,
    );

Future<AppState> _newState() async {
  final state = AppState();
  await Future<void>.delayed(Duration.zero);
  return state;
}
