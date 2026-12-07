class PhonicsVowelItem {
  const PhonicsVowelItem({
    required this.letter,
    required this.shortSound,
    required this.shortSpeakText,
    required this.shortApproxAr,
    required this.shortExamples,
    required this.longSound,
    required this.longSpeakText,
    required this.longApproxAr,
    required this.longExamples,
  });

  final String letter;
  final String shortSound;
  final String shortSpeakText;
  final String shortApproxAr;
  final List<String> shortExamples;
  final String longSound;
  final String longSpeakText;
  final String longApproxAr;
  final List<String> longExamples;

  Map<String, dynamic> toMap() => {
        'letter': letter,
        'short_sound': shortSound,
        'short_speak_text': shortSpeakText,
        'short_approx_ar': shortApproxAr,
        'short_examples': shortExamples,
        'long_sound': longSound,
        'long_speak_text': longSpeakText,
        'long_approx_ar': longApproxAr,
        'long_examples': longExamples,
      };

  factory PhonicsVowelItem.fromMap(Map<dynamic, dynamic> map) {
    return PhonicsVowelItem(
      letter: map['letter'] as String,
      shortSound: map['short_sound'] as String,
      shortSpeakText: map['short_speak_text'] as String,
      shortApproxAr: map['short_approx_ar'] as String,
      shortExamples:
          ((map['short_examples'] as List?) ?? const []).cast<String>(),
      longSound: map['long_sound'] as String,
      longSpeakText: map['long_speak_text'] as String,
      longApproxAr: map['long_approx_ar'] as String,
      longExamples:
          ((map['long_examples'] as List?) ?? const []).cast<String>(),
    );
  }
}

class PhonicsConsonantItem {
  const PhonicsConsonantItem({
    required this.letter,
    required this.soundSymbol,
    required this.speakText,
    required this.approxAr,
    required this.guideAr,
    required this.sampleWord,
    required this.sampleMeaningAr,
  });

  final String letter;
  final String soundSymbol;
  final String speakText;
  final String approxAr;
  final String guideAr;
  final String sampleWord;
  final String sampleMeaningAr;

  Map<String, dynamic> toMap() => {
        'letter': letter,
        'sound_symbol': soundSymbol,
        'speak_text': speakText,
        'approx_ar': approxAr,
        'guide_ar': guideAr,
        'sample_word': sampleWord,
        'sample_meaning_ar': sampleMeaningAr,
      };

  factory PhonicsConsonantItem.fromMap(Map<dynamic, dynamic> map) {
    return PhonicsConsonantItem(
      letter: map['letter'] as String,
      soundSymbol: map['sound_symbol'] as String,
      speakText: map['speak_text'] as String,
      approxAr: map['approx_ar'] as String,
      guideAr: map['guide_ar'] as String,
      sampleWord: map['sample_word'] as String,
      sampleMeaningAr: map['sample_meaning_ar'] as String,
    );
  }
}

class PhonicsSyllable {
  const PhonicsSyllable({
    required this.consonant,
    required this.vowel,
    required this.syllable,
    required this.speakText,
    required this.approxAr,
    required this.isRealWord,
    required this.exampleWords,
  });

  final String consonant;
  final String vowel;
  final String syllable;
  final String speakText;
  final String approxAr;
  final bool isRealWord;
  final List<String> exampleWords;

  Map<String, dynamic> toMap() => {
        'consonant': consonant,
        'vowel': vowel,
        'syllable': syllable,
        'speak_text': speakText,
        'approx_ar': approxAr,
        'is_real_word': isRealWord,
        'example_words': exampleWords,
      };

  factory PhonicsSyllable.fromMap(Map<dynamic, dynamic> map) {
    return PhonicsSyllable(
      consonant: map['consonant'] as String,
      vowel: map['vowel'] as String,
      syllable: map['syllable'] as String,
      speakText: map['speak_text'] as String,
      approxAr: map['approx_ar'] as String,
      isRealWord: (map['is_real_word'] as bool?) ?? false,
      exampleWords:
          ((map['example_words'] as List?) ?? const []).cast<String>(),
    );
  }
}

class WordBuildingItem {
  const WordBuildingItem({
    required this.id,
    required this.word,
    required this.parts,
    required this.partSounds,
    required this.phonetic,
    required this.meaningAr,
    required this.emoji,
    required this.levelNumber,
  });

  final String id;
  final String word;
  final List<String> parts;
  final List<String> partSounds;
  final String phonetic;
  final String meaningAr;
  final String emoji;
  final int levelNumber;

  Map<String, dynamic> toMap() => {
        'id': id,
        'word': word,
        'parts': parts,
        'part_sounds': partSounds,
        'phonetic': phonetic,
        'meaning_ar': meaningAr,
        'emoji': emoji,
        'level_number': levelNumber,
      };

  factory WordBuildingItem.fromMap(Map<dynamic, dynamic> map) {
    return WordBuildingItem(
      id: map['id'] as String,
      word: map['word'] as String,
      parts: ((map['parts'] as List?) ?? const []).cast<String>(),
      partSounds: ((map['part_sounds'] as List?) ?? const []).cast<String>(),
      phonetic: (map['phonetic'] as String?) ?? '',
      meaningAr: map['meaning_ar'] as String,
      emoji: (map['emoji'] as String?) ?? '📘',
      levelNumber: (map['level_number'] as num?)?.toInt() ?? 6,
    );
  }
}

class PhonicsSentenceItem {
  const PhonicsSentenceItem({
    required this.id,
    required this.sentenceEn,
    required this.sentenceAr,
    required this.focusPattern,
  });

  final String id;
  final String sentenceEn;
  final String sentenceAr;
  final String focusPattern;

  Map<String, dynamic> toMap() => {
        'id': id,
        'sentence_en': sentenceEn,
        'sentence_ar': sentenceAr,
        'focus_pattern': focusPattern,
      };

  factory PhonicsSentenceItem.fromMap(Map<dynamic, dynamic> map) {
    return PhonicsSentenceItem(
      id: map['id'] as String,
      sentenceEn: map['sentence_en'] as String,
      sentenceAr: map['sentence_ar'] as String,
      focusPattern: (map['focus_pattern'] as String?) ?? '',
    );
  }
}

class PhonicsLevel {
  const PhonicsLevel({
    required this.levelNumber,
    required this.titleAr,
    required this.titleEn,
    required this.subtitleAr,
    required this.subtitleEn,
    required this.xpReward,
    required this.kind,
  });

  final int levelNumber;
  final String titleAr;
  final String titleEn;
  final String subtitleAr;
  final String subtitleEn;
  final int xpReward;
  final String kind; // alphabet | sounds | vowels | consonants | blending | short_words | long_vowels | digraphs_silent | word_reading | sentence_reading

  String titleFor(String locale) => locale == 'ar' ? titleAr : titleEn;
  String subtitleFor(String locale) => locale == 'ar' ? subtitleAr : subtitleEn;

  Map<String, dynamic> toMap() => {
        'level_number': levelNumber,
        'title_ar': titleAr,
        'title_en': titleEn,
        'subtitle_ar': subtitleAr,
        'subtitle_en': subtitleEn,
        'xp_reward': xpReward,
        'kind': kind,
      };

  factory PhonicsLevel.fromMap(Map<dynamic, dynamic> map) {
    return PhonicsLevel(
      levelNumber: (map['level_number'] as num).toInt(),
      titleAr: map['title_ar'] as String,
      titleEn: map['title_en'] as String,
      subtitleAr: map['subtitle_ar'] as String,
      subtitleEn: map['subtitle_en'] as String,
      xpReward: (map['xp_reward'] as num?)?.toInt() ?? 30,
      kind: map['kind'] as String,
    );
  }
}
