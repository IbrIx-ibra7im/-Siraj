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
  });

  final int position;
  final String upper;
  final String lower;
  final String nameAr;
  final String? nameArUk;
  final String phonetic;
  final String? audioUsUrl;
  final String? audioUkUrl;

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
    );
  }
}
