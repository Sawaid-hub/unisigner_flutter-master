enum Screen {
  home,
  translator,
  dictionary,
  profile,
  account,
  editProfile,
  changePassword,
  privacySecurity,
  helpSupport,
  about,
}

enum TranslationMode { deafToHearing, hearingToDeaf }

enum SignLanguage { psl }

class Message {
  final String id;
  final String type; // 'sign' | 'text' | 'voice'
  final String content;
  final String translation;
  final DateTime timestamp;
  final TranslationMode mode;
  final SignLanguage language;

  Message({
    required this.id,
    required this.type,
    required this.content,
    required this.translation,
    required this.timestamp,
    required this.mode,
    required this.language,
  });
}

class UserStats {
  int totalTranslations;
  int signsLearned;
  int streakDays;
  int minutesUsed;
  SignLanguage favoriteLanguage;

  UserStats({
    required this.totalTranslations,
    required this.signsLearned,
    required this.streakDays,
    required this.minutesUsed,
    required this.favoriteLanguage,
  });
}

class SavedPhrase {
  final String id;
  final String phrase;
  final String category;
  bool isFavorite;

  SavedPhrase({
    required this.id,
    required this.phrase,
    required this.category,
    required this.isFavorite,
  });
}

class SignEntry {
  const SignEntry({
    required this.id,
    required this.word,
    required this.category,
    required this.difficulty,
    required this.description,
    this.mediaPath,
  });

  final String id;
  final String word;
  final String category;
  final String difficulty;
  final String description;
  final String? mediaPath;

  factory SignEntry.fromRow(Map<String, dynamic> row) => SignEntry(
    id: row['id'] as String,
    word: row['term'] as String,
    category: row['category'] as String,
    difficulty: row['difficulty'] as String,
    description: row['description'] as String,
    mediaPath: row['media_path'] as String?,
  );
}

class ProfileData {
  String name;
  String email;
  String initials;
  String? avatarUrl;

  ProfileData({
    required this.name,
    required this.email,
    required this.initials,
    this.avatarUrl,
  });
}
