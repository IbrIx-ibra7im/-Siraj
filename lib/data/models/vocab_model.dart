class ExampleSentence {
  const ExampleSentence({
    required this.id,
    required this.vocabularyId,
    required this.sentenceEn,
    required this.sentenceAr,
  });

  final String id;
  final String vocabularyId;
  final String sentenceEn;
  final String sentenceAr;

  Map<String, dynamic> toMap() => {
        'id': id,
        'vocabulary_id': vocabularyId,
        'sentence_en': sentenceEn,
        'sentence_ar': sentenceAr,
      };

  factory ExampleSentence.fromMap(Map<dynamic, dynamic> map) {
    return ExampleSentence(
      id: map['id'] as String,
      vocabularyId: map['vocabulary_id'] as String,
      sentenceEn: map['sentence_en'] as String,
      sentenceAr: map['sentence_ar'] as String,
    );
  }
}

class Vocab {
  const Vocab({
    required this.id,
    required this.lessonId,
    required this.wordEn,
    required this.translationAr,
    this.phonetic = '',
    this.audioUsUrl,
    this.audioUkUrl,
    this.kind = 'word',
    this.pronunciationAr = '',
    this.imageUrl,
    this.tense,
    this.pairId,
    this.category,
    this.silentIdx = const [],
    this.ruleId,
    this.examples = const [],
  });

  final String id;
  final String lessonId;
  final String wordEn;
  final String translationAr;
  final String phonetic;
  final String? audioUsUrl;
  final String? audioUkUrl;
  final String kind; // 'word' | 'verb' | 'phrase'
  final String pronunciationAr;
  final String? imageUrl;
  final String? tense; // 'present' | 'past' | null
  final String? pairId;
  final String? category; // 'pronouns' | 'verbs' | 'prepositions' | ...
  final List<int> silentIdx;
  final String? ruleId;
  final List<ExampleSentence> examples;

  Set<int> get silentSet => silentIdx.toSet();

  Map<String, dynamic> toMap() => {
        'id': id,
        'lesson_id': lessonId,
        'word_en': wordEn,
        'translation_ar': translationAr,
        'phonetic': phonetic,
        'audio_us_url': audioUsUrl,
        'audio_uk_url': audioUkUrl,
        'kind': kind,
        'pronunciation_ar': pronunciationAr,
        'image_url': imageUrl,
        'tense': tense,
        'pair_id': pairId,
        'category': category,
        'silent_idx': silentIdx,
        'rule_id': ruleId,
        'examples': examples.map((e) => e.toMap()).toList(),
      };

  factory Vocab.fromMap(Map<dynamic, dynamic> map) {
    final rawExamples = (map['examples'] as List?) ?? const [];
    final rawSilent = (map['silent_idx'] as List?) ?? const [];
    return Vocab(
      id: map['id'] as String,
      lessonId: map['lesson_id'] as String,
      wordEn: map['word_en'] as String,
      translationAr: map['translation_ar'] as String,
      phonetic: (map['phonetic'] as String?) ?? '',
      audioUsUrl: map['audio_us_url'] as String?,
      audioUkUrl: map['audio_uk_url'] as String?,
      kind: (map['kind'] as String?) ?? 'word',
      pronunciationAr: (map['pronunciation_ar'] as String?) ?? '',
      imageUrl: map['image_url'] as String?,
      tense: map['tense'] as String?,
      pairId: map['pair_id'] as String?,
      category: map['category'] as String?,
      silentIdx: rawSilent.map((e) => (e as num).toInt()).toList(),
      ruleId: map['rule_id'] as String?,
      examples: rawExamples
          .map((e) => ExampleSentence.fromMap(e as Map<dynamic, dynamic>))
          .toList(),
    );
  }
}
