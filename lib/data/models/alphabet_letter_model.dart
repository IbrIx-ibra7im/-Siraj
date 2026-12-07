class AlphabetLetter {
  const AlphabetLetter({
    required this.position,
    required this.upper,
    required this.lower,
    required this.nameAr,
    this.nameArUk,
    required this.phonetic,
    this.audioUsUrl,
    this.audioUkUrl,
    this.letterSound = '',
    this.soundSpeakText = '',
    this.soundApproxAr = '',
    this.pronunciationGuideAr = '',
    this.exampleWord = '',
    this.exampleMeaningAr = '',
    this.exampleEmoji = '',
    this.imageUrl,
  });

  final int position;
  final String upper;
  final String lower;
  final String nameAr;
  final String? nameArUk;
  final String phonetic;
  final String? audioUsUrl;
  final String? audioUkUrl;
  final String letterSound;
  final String soundSpeakText;
  final String soundApproxAr;
  final String pronunciationGuideAr;
  final String exampleWord;
  final String exampleMeaningAr;
  final String exampleEmoji;
  final String? imageUrl;

  String displayArabicName(String accent) {
    if (accent == 'uk' && nameArUk != null && nameArUk!.isNotEmpty) {
      return nameArUk!;
    }
    return nameAr;
  }

  Map<String, dynamic> toMap() => {
        'position': position,
        'upper': upper,
        'lower': lower,
        'name_ar': nameAr,
        'name_ar_uk': nameArUk,
        'phonetic': phonetic,
        'audio_us_url': audioUsUrl,
        'audio_uk_url': audioUkUrl,
        'letter_sound': letterSound,
        'sound_speak_text': soundSpeakText,
        'sound_approx_ar': soundApproxAr,
        'pronunciation_guide_ar': pronunciationGuideAr,
        'example_word': exampleWord,
        'example_meaning_ar': exampleMeaningAr,
        'example_emoji': exampleEmoji,
        'image_url': imageUrl,
      };

  factory AlphabetLetter.fromMap(Map<dynamic, dynamic> map) {
    return AlphabetLetter(
      position: (map['position'] as num).toInt(),
      upper: map['upper'] as String,
      lower: map['lower'] as String,
      nameAr: map['name_ar'] as String,
      nameArUk: map['name_ar_uk'] as String?,
      phonetic: (map['phonetic'] as String?) ?? '',
      audioUsUrl: map['audio_us_url'] as String?,
      audioUkUrl: map['audio_uk_url'] as String?,
      letterSound: (map['letter_sound'] as String?) ?? '',
      soundSpeakText: (map['sound_speak_text'] as String?) ?? '',
      soundApproxAr: (map['sound_approx_ar'] as String?) ?? '',
      pronunciationGuideAr: (map['pronunciation_guide_ar'] as String?) ?? '',
      exampleWord: (map['example_word'] as String?) ?? '',
      exampleMeaningAr: (map['example_meaning_ar'] as String?) ?? '',
      exampleEmoji: (map['example_emoji'] as String?) ?? '',
      imageUrl: map['image_url'] as String?,
    );
  }
}
