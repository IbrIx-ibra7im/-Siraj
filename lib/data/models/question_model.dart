class QuestionTranslation {
  const QuestionTranslation({
    required this.questionId,
    required this.locale,
    required this.prompt,
    required this.options,
    this.explanation,
  });

  final String questionId;
  final String locale;
  final String prompt;
  final List<String> options;
  final String? explanation;

  Map<String, dynamic> toMap() => {
        'question_id': questionId,
        'locale': locale,
        'prompt': prompt,
        'options': options,
        'explanation': explanation,
      };

  factory QuestionTranslation.fromMap(Map<dynamic, dynamic> map) {
    return QuestionTranslation(
      questionId: map['question_id'] as String,
      locale: map['locale'] as String,
      prompt: map['prompt'] as String,
      options: ((map['options'] as List?) ?? const [])
          .map((e) => e as String)
          .toList(),
      explanation: map['explanation'] as String?,
    );
  }
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.lessonId,
    required this.correctIndex,
    required this.translations,
    this.audioWord,
  });

  final String id;
  final String lessonId;
  final int correctIndex;
  final Map<String, QuestionTranslation> translations;
  final String? audioWord;

  QuestionTranslation translationFor(String locale) {
    return translations[locale] ??
        translations['en'] ??
        translations.values.first;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'lesson_id': lessonId,
        'correct_index': correctIndex,
        'audio_word': audioWord,
        'translations':
            translations.map((k, v) => MapEntry(k, v.toMap())),
      };

  factory QuizQuestion.fromMap(Map<dynamic, dynamic> map) {
    final rawTranslations =
        (map['translations'] as Map?) ?? <dynamic, dynamic>{};
    final translations = <String, QuestionTranslation>{};
    for (final entry in rawTranslations.entries) {
      translations[entry.key as String] =
          QuestionTranslation.fromMap(entry.value as Map<dynamic, dynamic>);
    }
    return QuizQuestion(
      id: map['id'] as String,
      lessonId: map['lesson_id'] as String,
      correctIndex: (map['correct_index'] as num).toInt(),
      audioWord: map['audio_word'] as String?,
      translations: translations,
    );
  }
}
