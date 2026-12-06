class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.isGuest,
    this.email,
    this.uiLocale = 'ar',
    this.explanationLang = 'ar',
    this.audioLang = 'en',
    this.accent = 'us',
    this.syncedWithCloud = false,
  });

  final String id;
  final String displayName;
  final bool isGuest;
  final String? email;
  final String uiLocale;
  final String explanationLang;
  final String audioLang;
  final String accent;
  final bool syncedWithCloud;

  UserProfile copyWith({
    String? id,
    String? displayName,
    bool? isGuest,
    String? email,
    String? uiLocale,
    String? explanationLang,
    String? audioLang,
    String? accent,
    bool? syncedWithCloud,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      isGuest: isGuest ?? this.isGuest,
      email: email ?? this.email,
      uiLocale: uiLocale ?? this.uiLocale,
      explanationLang: explanationLang ?? this.explanationLang,
      audioLang: audioLang ?? this.audioLang,
      accent: accent ?? this.accent,
      syncedWithCloud: syncedWithCloud ?? this.syncedWithCloud,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'display_name': displayName,
        'is_guest': isGuest,
        'email': email,
        'ui_locale': uiLocale,
        'explanation_lang': explanationLang,
        'audio_lang': audioLang,
        'accent': accent,
        'synced_with_cloud': syncedWithCloud,
      };

  factory UserProfile.fromMap(Map<dynamic, dynamic> map) {
    return UserProfile(
      id: (map['id'] as String?) ?? 'guest',
      displayName: (map['display_name'] as String?) ?? 'Student',
      isGuest: (map['is_guest'] as bool?) ?? true,
      email: map['email'] as String?,
      uiLocale: (map['ui_locale'] as String?) ?? 'ar',
      explanationLang: (map['explanation_lang'] as String?) ?? 'ar',
      audioLang: (map['audio_lang'] as String?) ?? 'en',
      accent: (map['accent'] as String?) ?? 'us',
      syncedWithCloud: (map['synced_with_cloud'] as bool?) ?? false,
    );
  }
}
