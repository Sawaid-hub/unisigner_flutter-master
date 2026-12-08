import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/types.dart';

class AppState extends ChangeNotifier {
  Screen _currentScreen = Screen.home;
  bool _hasCompletedOnboarding = false;
  final List<Message> _messages = [];
  SignLanguage _selectedLanguage = SignLanguage.psl;
  bool _darkMode = false;

  ProfileData _profileData = ProfileData(
    name: "John Doe",
    email: "john.doe@email.com",
    initials: "JD",
  );

  final UserStats _userStats = UserStats(
    totalTranslations: 127,
    signsLearned: 45,
    streakDays: 7,
    minutesUsed: 342,
    favoriteLanguage: SignLanguage.psl,
  );

  final List<SavedPhrase> _savedPhrases = [
    SavedPhrase(
      id: "1",
      phrase: "Hello, how are you?",
      category: "Greetings",
      isFavorite: true,
    ),
    SavedPhrase(
      id: "2",
      phrase: "Thank you very much",
      category: "Gratitude",
      isFavorite: true,
    ),
    SavedPhrase(
      id: "3",
      phrase: "Nice to meet you",
      category: "Greetings",
      isFavorite: false,
    ),
    SavedPhrase(
      id: "4",
      phrase: "I need help",
      category: "Emergency",
      isFavorite: true,
    ),
    SavedPhrase(
      id: "5",
      phrase: "Where is the restroom?",
      category: "Questions",
      isFavorite: false,
    ),
  ];

  // Getters
  Screen get currentScreen => _currentScreen;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  List<Message> get messages => _messages;
  SignLanguage get selectedLanguage => _selectedLanguage;
  bool get darkMode => _darkMode;
  ProfileData get profileData => _profileData;
  UserStats get userStats => _userStats;
  List<SavedPhrase> get savedPhrases => _savedPhrases;

  AppState() {
    _loadOnboardingStatus();
  }

  Future<void> _loadOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _hasCompletedOnboarding =
        prefs.getBool('unisigner_onboarding_completed') ?? false;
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
  }

  void setSelectedLanguage(SignLanguage lang) {
    _selectedLanguage = lang;
    notifyListeners();
  }

  void addMessage(Message message) {
    _messages.insert(0, message);
    _userStats.totalTranslations += 1;
    notifyListeners();
  }

  void toggleFavorite(String phraseId) {
    final index = _savedPhrases.indexWhere((p) => p.id == phraseId);
    if (index != -1) {
      _savedPhrases[index].isFavorite = !_savedPhrases[index].isFavorite;
      notifyListeners();
    }
  }

  void addPhrase(String phrase, String category) {
    final newPhrase = SavedPhrase(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      phrase: phrase,
      category: category,
      isFavorite: false,
    );
    _savedPhrases.insert(0, newPhrase);
    notifyListeners();
  }

  void saveProfile(ProfileData data) {
    _profileData = data;
    notifyListeners();
  }
}
