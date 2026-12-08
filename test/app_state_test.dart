import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unisigner_flutter/models/types.dart';
import 'package:unisigner_flutter/providers/app_state.dart';
import 'package:unisigner_flutter/backend/saved_phrase_repository.dart';
import 'package:unisigner_flutter/backend/sign_catalog_repository.dart';
import 'package:unisigner_flutter/backend/translation_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AppState', () {
    test(
      'loads onboarding as incomplete by default and persists completion',
      () async {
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
      },
    );

    test(
      'notifies listeners when screen, theme, or language changes',
      () async {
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
      },
    );

    test('persists dark mode and profile picture between app states', () async {
      final state = await _newState();
      await state.completeOnboarding();
      state.setDarkMode(true);
      await state.setProfileAvatarBase64('ZmFrZS1pbWFnZQ==');
      await Future<void>.delayed(Duration.zero);

      final restoredState = await _newState();
      await Future<void>.delayed(Duration.zero);
      expect(restoredState.darkMode, isTrue);
      expect(restoredState.profileData.avatarBase64, 'ZmFrZS1pbWFnZQ==');
      restoredState.dispose();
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

    test(
      'adds newest messages first and increments translation count',
      () async {
        final state = await _newState();
        final initialCount = state.userStats.totalTranslations;
        final older = _message('older', 'Hello');
        final newer = _message('newer', 'Goodbye');
        var notifications = 0;
        state.addListener(() => notifications++);

        await state.addMessage(older);
        await state.addMessage(newer);

        expect(state.messages, [newer, older]);
        expect(state.userStats.totalTranslations, initialCount + 2);
        expect(notifications, 2);
        state.dispose();
      },
    );

    test('toggles known phrase favorites and ignores unknown ids', () async {
      final state = await _newState();
      final phrase = state.savedPhrases.first;
      final wasFavorite = phrase.isFavorite;
      var notifications = 0;
      state.addListener(() => notifications++);

      await state.toggleFavorite(phrase.id);
      expect(phrase.isFavorite, !wasFavorite);
      expect(notifications, 1);

      await state.toggleFavorite('missing-id');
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

      final profile = ProfileData(
        name: 'Test Person',
        email: 'test@example.com',
        initials: 'TP',
      );
      state.saveProfile(profile);
      expect(state.profileData, same(profile));
      expect(notifications, 2);
      state.dispose();
    });

    test(
      'persists saved phrase creation, favorites, and deletion through its store',
      () async {
        final store = _FakeSavedPhraseStore();
        final state = AppState(savedPhraseStore: store);
        await state.refreshSavedPhrases();

        await state.createSavedPhrase('  Please help  ', '  Requests ');
        expect(store.phrases.single.phrase, 'Please help');
        expect(store.phrases.single.category, 'Requests');
        expect(state.savedPhrases.single.isFavorite, isFalse);

        final id = state.savedPhrases.single.id;
        await state.toggleFavorite(id);
        expect(state.savedPhrases.single.isFavorite, isTrue);

        await state.deleteSavedPhrase(id);
        expect(store.phrases, isEmpty);
        expect(state.savedPhrases, isEmpty);
        state.dispose();
      },
    );

    test('saves translations only after history is opted in', () async {
      final preferences = _FakeUserPreferencesStore();
      final history = _FakeTranslationHistoryStore();
      final state = AppState(
        userPreferencesStore: preferences,
        translationHistoryStore: history,
      );
      final message = _message('one', 'Hello');

      expect(state.saveTranslationHistory, isFalse);
      await state.addMessage(message);
      expect(history.saved, isEmpty);

      await state.setSaveTranslationHistory(true);
      expect(preferences.value.saveTranslationHistory, isTrue);
      await state.addMessage(message);
      expect(history.saved, hasLength(1));
      expect(history.saved.single.translation, 'Hello');

      await state.clearTranslationHistory();
      expect(history.clearCount, 1);
      expect(state.messages, isEmpty);

      await state.setSaveTranslationHistory(false);
      await state.addMessage(_message('two', 'Thanks'));
      expect(history.createCount, 1);
      state.dispose();
    });

    test('loads the published sign catalog through its store', () async {
      final store = _FakeSignCatalogStore();
      final state = AppState(signCatalogStore: store);

      await state.refreshSignCatalog();
      expect(state.signCatalogConfigured, isTrue);
      expect(state.signCatalogLoading, isFalse);
      expect(state.signEntries, hasLength(1));
      expect(state.signEntries.single.word, 'Hello');
      state.dispose();
    });
  });
}

class _FakeSavedPhraseStore implements SavedPhraseStore {
  final List<SavedPhrase> phrases = [];
  var _nextId = 0;

  @override
  Future<List<SavedPhrase>> listMine() async =>
      phrases.map(_copyPhrase).toList();

  @override
  Future<SavedPhrase> create(String phrase, String category) async {
    final created = SavedPhrase(
      id: '${_nextId++}',
      phrase: phrase,
      category: category,
      isFavorite: false,
    );
    phrases.add(created);
    return _copyPhrase(created);
  }

  @override
  Future<SavedPhrase> setFavorite(String id, bool isFavorite) async {
    final phrase = phrases.singleWhere((item) => item.id == id);
    phrase.isFavorite = isFavorite;
    return _copyPhrase(phrase);
  }

  @override
  Future<void> delete(String id) async {
    phrases.removeWhere((item) => item.id == id);
  }

  SavedPhrase _copyPhrase(SavedPhrase phrase) => SavedPhrase(
    id: phrase.id,
    phrase: phrase.phrase,
    category: phrase.category,
    isFavorite: phrase.isFavorite,
  );
}

class _FakeUserPreferencesStore implements UserPreferencesStore {
  UserPreferences value = const UserPreferences();

  @override
  Future<UserPreferences?> getMine() async => value;

  @override
  Future<void> setDarkMode(bool darkMode) async {
    value = UserPreferences(
      darkMode: darkMode,
      saveTranslationHistory: value.saveTranslationHistory,
      shareAnalytics: value.shareAnalytics,
    );
  }

  @override
  Future<void> setSaveTranslationHistory(bool saveHistory) async {
    value = UserPreferences(
      darkMode: value.darkMode,
      saveTranslationHistory: saveHistory,
      shareAnalytics: value.shareAnalytics,
    );
  }

  @override
  Future<void> setShareAnalytics(bool shareAnalytics) async {
    value = UserPreferences(
      darkMode: value.darkMode,
      saveTranslationHistory: value.saveTranslationHistory,
      shareAnalytics: shareAnalytics,
    );
  }
}

class _FakeTranslationHistoryStore implements TranslationHistoryStore {
  final List<Message> saved = [];
  int clearCount = 0;
  int createCount = 0;

  @override
  Future<List<Message>> listMine() async => List.of(saved);

  @override
  Future<void> create(Message message) async {
    createCount++;
    saved.insert(0, message);
  }

  @override
  Future<void> clearMine() async {
    clearCount++;
    saved.clear();
  }
}

class _FakeSignCatalogStore implements SignCatalogStore {
  @override
  Future<List<SignEntry>> listPublished(String languageCode) async => [
    const SignEntry(
      id: 'sign-1',
      word: 'Hello',
      category: 'Greetings',
      difficulty: 'beginner',
      description: 'Reviewed greeting sign',
    ),
  ];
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
