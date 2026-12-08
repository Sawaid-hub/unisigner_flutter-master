import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../backend/auth_repository.dart';
import '../backend/sign_catalog_repository.dart';
import '../backend/saved_phrase_repository.dart';
import '../backend/translation_repository.dart';
import '../models/types.dart';

class AppState extends ChangeNotifier {
  AppState({
    AuthRepository? authRepository,
    ProfileRepository? profileRepository,
    SignCatalogStore? signCatalogStore,
    SignFavoriteStore? signFavoriteStore,
    SavedPhraseStore? savedPhraseStore,
    UserPreferencesStore? userPreferencesStore,
    TranslationHistoryStore? translationHistoryStore,
  }) : _authRepository = authRepository,
       _profileRepository = profileRepository,
       _signCatalogStore = signCatalogStore,
       _signFavoriteStore = signFavoriteStore,
       _savedPhraseStore = savedPhraseStore,
       _userPreferencesStore = userPreferencesStore,
       _translationHistoryStore = translationHistoryStore {
    _loadOnboardingStatus();
    if (signCatalogStore != null) {
      unawaited(refreshSignCatalog());
    }
    if (authRepository != null) {
      _authSubscription = authRepository.authStateChanges.listen((_) {
        unawaited(_handleAuthChange());
      });
      unawaited(_handleAuthChange());
    }
  }

  Screen _currentScreen = Screen.home;
  bool _hasCompletedOnboarding = false;
  final List<Message> _messages = [];
  SignLanguage _selectedLanguage = SignLanguage.psl;
  bool _darkMode = false;
  bool _saveTranslationHistory = false;
  bool _shareAnalytics = false;

  ProfileData _profileData = ProfileData(
    name: 'Guest',
    email: '',
    initials: 'G',
  );
  List<SavedPhrase> _savedPhrases = [];
  Set<String> _signFavoriteIds = {};

  final AuthRepository? _authRepository;
  final ProfileRepository? _profileRepository;
  final SignCatalogStore? _signCatalogStore;
  final SignFavoriteStore? _signFavoriteStore;
  final SavedPhraseStore? _savedPhraseStore;
  final UserPreferencesStore? _userPreferencesStore;
  final TranslationHistoryStore? _translationHistoryStore;
  StreamSubscription<dynamic>? _authSubscription;
  String? _lastAuthUserId;
  bool _hasHandledAuthEvent = false;
  int _authGeneration = 0;
  bool _isDisposed = false;
  bool _savedPhrasesLoading = false;
  String? _savedPhrasesError;
  bool _historyLoading = false;
  String? _historyError;
  String? _preferencesError;
  List<SignEntry> _signEntries = [];
  bool _signCatalogLoading = false;
  String? _signCatalogError;
  String? _signFavoritesError;
  bool _signFavoritesLoading = false;

  // Getters
  Screen get currentScreen => _currentScreen;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  List<Message> get messages => _messages;
  SignLanguage get selectedLanguage => _selectedLanguage;
  bool get darkMode => _darkMode;
  bool get saveTranslationHistory => _saveTranslationHistory;
  bool get shareAnalytics => _shareAnalytics;
  ProfileData get profileData => _profileData;
  List<SavedPhrase> get savedPhrases => _savedPhrases;
  Set<String> get signFavoriteIds => Set.unmodifiable(_signFavoriteIds);
  String? get signFavoritesError => _signFavoritesError;
  bool get signFavoritesLoading => _signFavoritesLoading;
  bool get savedPhrasesLoading => _savedPhrasesLoading;
  String? get savedPhrasesError => _savedPhrasesError;
  bool get historyLoading => _historyLoading;
  String? get historyError => _historyError;
  String? get preferencesError => _preferencesError;
  List<SignEntry> get signEntries => _signEntries;
  bool get signCatalogConfigured => _signCatalogStore != null;
  bool get signCatalogLoading => _signCatalogLoading;
  String? get signCatalogError => _signCatalogError;
  bool get savedPhrasesRequireSignIn =>
      _savedPhraseStore != null &&
      _authRepository != null &&
      _authRepository.currentUser == null;
  bool get backendRequiresSignIn =>
      _authRepository != null && _authRepository.currentUser == null;

  @override
  void dispose() {
    _isDisposed = true;
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  Future<void> _loadOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _hasCompletedOnboarding =
        prefs.getBool('unisigner_onboarding_completed') ?? false;
    if (_authRepository == null || _authRepository.currentUser == null) {
      _darkMode = prefs.getBool('unisigner_dark_mode') ?? false;
    }
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('unisigner_onboarding_completed', true);
    _hasCompletedOnboarding = true;
    notifyListeners();
  }

  void setCurrentScreen(Screen screen) {
    _currentScreen = screen;
    notifyListeners();
  }

  void setDarkMode(bool value) {
    _darkMode = value;
    notifyListeners();
    if (_authRepository == null || _authRepository.currentUser == null) {
      unawaited(
        SharedPreferences.getInstance().then(
          (prefs) => prefs.setBool('unisigner_dark_mode', value),
        ),
      );
    }
    unawaited(_persistPreference((store) => store.setDarkMode(value)));
  }

  void setProfileAvatarUrl(String value) {
    _profileData.avatarUrl = value;
    notifyListeners();
  }

  Future<void> setSaveTranslationHistory(bool value) async {
    final requestGeneration = _authGeneration;
    _preferencesError = null;
    if (!value) {
      _saveTranslationHistory = false;
      notifyListeners();
      await _persistPreference(
        (store) => store.setSaveTranslationHistory(false),
      );
      return;
    }

    await _persistPreference((store) => store.setSaveTranslationHistory(true));
    if (requestGeneration != _authGeneration) return;
    if (_preferencesError != null) return;
    _saveTranslationHistory = true;
    notifyListeners();
    await refreshTranslationHistory();
  }

  Future<void> setShareAnalytics(bool value) async {
    _shareAnalytics = value;
    _preferencesError = null;
    notifyListeners();
    await _persistPreference((store) => store.setShareAnalytics(value));
  }

  void setSelectedLanguage(SignLanguage lang) {
    _selectedLanguage = lang;
    notifyListeners();
  }

  Future<void> addMessage(Message message) async {
    _messages.insert(0, message);
    notifyListeners();
    if (_saveTranslationHistory &&
        _translationHistoryStore != null &&
        (_authRepository == null || _authRepository.currentUser != null)) {
      await _persistMessage(message);
    }
  }

  Future<void> _handleAuthChange() async {
    final userId = _authRepository?.currentUser?.id;
    if (_hasHandledAuthEvent && userId == _lastAuthUserId) return;
    _hasHandledAuthEvent = true;
    _lastAuthUserId = userId;
    final generation = ++_authGeneration;
    _profileData = _guestProfile();
    _messages.clear();
    _historyLoading = false;
    _historyError = null;
    notifyListeners();
    await Future.wait([
      refreshProfile(generation: generation),
      refreshSavedPhrases(generation: generation),
      refreshSignFavorites(generation: generation),
      refreshUserPreferences(generation: generation),
    ]);
  }

  Future<void> refreshSignFavorites({int? generation}) async {
    final store = _signFavoriteStore;
    final requestGeneration = generation ?? _authGeneration;
    final userId = _authRepository?.currentUser?.id;
    if (store == null || userId == null) {
      _signFavoriteIds = {};
      _signFavoritesLoading = false;
      _signFavoritesError = null;
      notifyListeners();
      return;
    }

    _signFavoritesLoading = true;
    _signFavoritesError = null;
    notifyListeners();
    try {
      final favoriteIds = await store.listMine();
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _signFavoriteIds = favoriteIds;
    } catch (_) {
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _signFavoritesError = 'Could not load sign favorites. Please try again.';
    } finally {
      if (requestGeneration == _authGeneration) {
        _signFavoritesLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> toggleSignFavorite(String signId) async {
    final store = _signFavoriteStore;
    final userId = _authRepository?.currentUser?.id;
    if (store == null || userId == null) {
      _signFavoritesError = 'Sign in to save sign favorites.';
      notifyListeners();
      return;
    }
    final requestGeneration = _authGeneration;
    final isFavorite = _signFavoriteIds.contains(signId);
    _signFavoritesError = null;
    try {
      await store.setFavorite(signId, !isFavorite);
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      if (isFavorite) {
        _signFavoriteIds.remove(signId);
      } else {
        _signFavoriteIds.add(signId);
      }
    } catch (_) {
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _signFavoritesError = 'Could not update that sign favorite.';
    }
    notifyListeners();
  }

  bool _isCurrentAccountRequest(int generation, String? userId) =>
      generation == _authGeneration &&
      _authRepository?.currentUser?.id == userId;

  Future<void> refreshProfile({int? generation}) async {
    final auth = _authRepository;
    final profiles = _profileRepository;
    if (auth == null || profiles == null) return;
    final requestGeneration = generation ?? _authGeneration;
    final user = auth.currentUser;
    final userId = user?.id;
    if (user == null) {
      _profileData = _guestProfile();
      notifyListeners();
      return;
    }

    var name = (user.userMetadata?['display_name'] as String?)?.trim();
    try {
      final row = await profiles.getMyProfile();
      final profileName = row?['display_name'] as String?;
      if (profileName != null && profileName.trim().isNotEmpty) {
        name = profileName.trim();
      }
    } catch (_) {
      // Keep the auth metadata fallback when the profile request is unavailable.
    }
    if (!_isCurrentAccountRequest(requestGeneration, userId)) return;

    final email = user.email ?? '';
    final visibleName = name == null || name.isEmpty ? email : name;
    final initials = visibleName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    _profileData = ProfileData(
      name: visibleName.isEmpty ? 'Guest' : visibleName,
      email: email,
      initials: initials.isEmpty ? 'G' : initials,
      avatarUrl: user.userMetadata?['avatar_url'] as String?,
    );
    notifyListeners();
  }

  ProfileData _guestProfile() =>
      ProfileData(name: 'Guest', email: '', initials: 'G');

  Future<void> refreshUserPreferences({int? generation}) async {
    final store = _userPreferencesStore;
    if (store == null) return;
    final requestGeneration = generation ?? _authGeneration;
    final userId = _authRepository?.currentUser?.id;
    if (_authRepository != null && _authRepository.currentUser == null) {
      _saveTranslationHistory = false;
      _shareAnalytics = false;
      _messages.clear();
      _preferencesError = null;
      notifyListeners();
      return;
    }

    // Drop the previous user's state before making an account-scoped request.
    _darkMode = false;
    _saveTranslationHistory = false;
    _shareAnalytics = false;
    _messages.clear();
    _preferencesError = null;
    notifyListeners();
    try {
      final preferences = await store.getMine() ?? const UserPreferences();
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _darkMode = preferences.darkMode;
      _saveTranslationHistory = preferences.saveTranslationHistory;
      _shareAnalytics = preferences.shareAnalytics;
      notifyListeners();
      if (_saveTranslationHistory) {
        await refreshTranslationHistory(generation: requestGeneration);
      } else {
        _messages.clear();
        notifyListeners();
      }
    } catch (_) {
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _preferencesError = 'Could not load your settings. Please try again.';
      _saveTranslationHistory = false;
      _messages.clear();
      notifyListeners();
    }
  }

  Future<void> _persistPreference(
    Future<void> Function(UserPreferencesStore store) update,
  ) async {
    final store = _userPreferencesStore;
    if (store == null ||
        (_authRepository != null && _authRepository.currentUser == null)) {
      return;
    }
    final requestGeneration = _authGeneration;
    final userId = _authRepository?.currentUser?.id;
    try {
      await update(store);
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _preferencesError = null;
    } catch (_) {
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _preferencesError = 'Could not save your settings. Please try again.';
    }
    notifyListeners();
  }

  Future<void> refreshTranslationHistory({int? generation}) async {
    final store = _translationHistoryStore;
    if (store == null) return;
    final requestGeneration = generation ?? _authGeneration;
    final userId = _authRepository?.currentUser?.id;
    if (_authRepository != null && _authRepository.currentUser == null) {
      _messages.clear();
      _historyError = null;
      _historyLoading = false;
      notifyListeners();
      return;
    }
    if (!_saveTranslationHistory) {
      _messages.clear();
      _historyLoading = false;
      notifyListeners();
      return;
    }

    _historyLoading = true;
    _historyError = null;
    _messages.clear();
    notifyListeners();
    try {
      final messages = await store.listMine();
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _messages.addAll(messages);
    } catch (_) {
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _historyError = 'Could not load translation history. Please try again.';
    } finally {
      if (requestGeneration == _authGeneration) {
        _historyLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> _persistMessage(Message message) async {
    final requestGeneration = _authGeneration;
    final userId = _authRepository?.currentUser?.id;
    try {
      await _translationHistoryStore!.create(message);
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _historyError = null;
    } catch (_) {
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _historyError = 'Could not save this translation to history.';
    }
    notifyListeners();
  }

  Future<void> clearTranslationHistory() async {
    final requestGeneration = _authGeneration;
    final userId = _authRepository?.currentUser?.id;
    _messages.clear();
    _historyError = null;
    notifyListeners();
    if (_translationHistoryStore == null ||
        (_authRepository != null && _authRepository.currentUser == null)) {
      return;
    }
    try {
      await _translationHistoryStore.clearMine();
    } catch (_) {
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _historyError = 'Could not clear saved history. Please try again.';
      notifyListeners();
    }
  }

  Future<void> refreshSavedPhrases({int? generation}) async {
    final store = _savedPhraseStore;
    if (store == null) return;
    final requestGeneration = generation ?? _authGeneration;
    final userId = _authRepository?.currentUser?.id;

    if (_authRepository != null && _authRepository.currentUser == null) {
      _savedPhrases = [];
      _savedPhrasesError = null;
      _savedPhrasesLoading = false;
      notifyListeners();
      return;
    }

    _savedPhrasesLoading = true;
    _savedPhrasesError = null;
    _savedPhrases = [];
    notifyListeners();
    try {
      final phrases = await store.listMine();
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _savedPhrases = phrases;
    } catch (_) {
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _savedPhrasesError = 'Could not load saved phrases. Please try again.';
    } finally {
      if (requestGeneration == _authGeneration) {
        _savedPhrasesLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> refreshSignCatalog() async {
    final store = _signCatalogStore;
    if (store == null) return;
    _signCatalogLoading = true;
    _signCatalogError = null;
    notifyListeners();
    try {
      _signEntries = await store.listPublished(_selectedLanguage.name);
    } catch (_) {
      _signCatalogError =
          'Could not load the sign dictionary. Please try again.';
    } finally {
      _signCatalogLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(String phraseId) async {
    final index = _savedPhrases.indexWhere((p) => p.id == phraseId);
    if (index < 0) return;

    final phrase = _savedPhrases[index];
    final nextValue = !phrase.isFavorite;
    final store = _savedPhraseStore;
    if (store == null) {
      _savedPhrasesError = 'Saved phrases are unavailable.';
      notifyListeners();
      return;
    }

    _savedPhrasesError = null;
    final requestGeneration = _authGeneration;
    final userId = _authRepository?.currentUser?.id;
    try {
      final saved = await store.setFavorite(phraseId, nextValue);
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _savedPhrases[index] = saved;
    } catch (_) {
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _savedPhrasesError = 'Could not update that saved phrase.';
    }
    notifyListeners();
  }

  Future<void> createSavedPhrase(String phrase, String category) async {
    final normalizedPhrase = SavedPhraseInput.validatePhrase(phrase);
    final normalizedCategory = SavedPhraseInput.normalizeCategory(category);
    final store = _savedPhraseStore;
    if (store == null) {
      _savedPhrasesError = 'Saved phrases are unavailable.';
      notifyListeners();
      return;
    }

    _savedPhrasesError = null;
    final requestGeneration = _authGeneration;
    final userId = _authRepository?.currentUser?.id;
    try {
      final saved = await store.create(normalizedPhrase, normalizedCategory);
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _savedPhrases.insert(0, saved);
    } catch (_) {
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _savedPhrasesError = 'Could not save that phrase. Please try again.';
    }
    notifyListeners();
  }

  Future<void> deleteSavedPhrase(String phraseId) async {
    final index = _savedPhrases.indexWhere((phrase) => phrase.id == phraseId);
    if (index < 0) return;
    final store = _savedPhraseStore;
    if (store == null) {
      _savedPhrasesError = 'Saved phrases are unavailable.';
      notifyListeners();
      return;
    }

    _savedPhrasesError = null;
    final requestGeneration = _authGeneration;
    final userId = _authRepository?.currentUser?.id;
    try {
      await store.delete(phraseId);
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _savedPhrases.removeAt(index);
    } catch (_) {
      if (!_isCurrentAccountRequest(requestGeneration, userId)) return;
      _savedPhrasesError = 'Could not delete that phrase. Please try again.';
    }
    notifyListeners();
  }

  void saveProfile(ProfileData data) {
    data.avatarUrl ??= _profileData.avatarUrl;
    _profileData = data;
    notifyListeners();
  }
}
