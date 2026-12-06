class LessonTranslation {
  const LessonTranslation({
    required this.lessonId,
    required this.locale,
    required this.title,
    required this.explanation,
  });

  final String lessonId;
  final String locale;
  final String title;
  final String explanation;

  Map<String, dynamic> toMap() => {
        'lesson_id': lessonId,
        'locale': locale,
        'title': title,
        'explanation': explanation,
      };

  factory LessonTranslation.fromMap(Map<dynamic, dynamic> map) {
    return LessonTranslation(
      lessonId: map['lesson_id'] as String,
      locale: map['locale'] as String,
      title: map['title'] as String,
      explanation: map['explanation'] as String,
    );
  }
}

enum LessonType { alphabet, templates, standard, silentLetters }

class LessonModel {
  const LessonModel({
    required this.id,
    required this.position,
    required this.lessonType,
    required this.translations,
    this.unitId,
  });

  final String id;
  final String? unitId;
  final int position;
  final LessonType lessonType;
  final Map<String, LessonTranslation> translations;

  LessonTranslation translationFor(String locale) {
    return translations[locale] ??
        translations['en'] ??
        translations.values.first;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'unit_id': unitId,
        'position': position,
        'lesson_type': lessonType.name,
        'translations':
            translations.map((k, v) => MapEntry(k, v.toMap())),
      };

  factory LessonModel.fromMap(Map<dynamic, dynamic> map) {
    final rawTranslations =
        (map['translations'] as Map?) ?? <dynamic, dynamic>{};
    final translations = <String, LessonTranslation>{};
    for (final entry in rawTranslations.entries) {
      translations[entry.key as String] =
          LessonTranslation.fromMap(entry.value as Map<dynamic, dynamic>);
    }
    return LessonModel(
      id: map['id'] as String,
      unitId: map['unit_id'] as String?,
      position: (map['position'] as num).toInt(),
      lessonType: LessonType.values.firstWhere(
        (e) => e.name == map['lesson_type'],
        orElse: () => LessonType.standard,
      ),
      translations: translations,
    );
  }
}
