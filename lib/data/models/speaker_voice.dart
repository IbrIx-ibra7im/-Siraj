enum SpeakerGender { female, male }

class SpeakerVoice {
  const SpeakerVoice({
    required this.id,
    required this.gender,
    required this.pitch,
    required this.rate,
    required this.baseFrequencyHz,
    required this.variantIndex,
  });

  final String id;
  final SpeakerGender gender;
  final double pitch;
  final double rate;
  final double baseFrequencyHz;
  final int variantIndex;

  bool get isFemale => gender == SpeakerGender.female;

  static const SpeakerVoice femaleCalm = SpeakerVoice(
    id: 'female_calm',
    gender: SpeakerGender.female,
    pitch: 1.12,
    rate: 0.45,
    baseFrequencyHz: 495.0,
    variantIndex: 0,
  );

  static const SpeakerVoice femaleClear = SpeakerVoice(
    id: 'female_clear',
    gender: SpeakerGender.female,
    pitch: 1.24,
    rate: 0.48,
    baseFrequencyHz: 540.0,
    variantIndex: 1,
  );

  static const SpeakerVoice maleDeep = SpeakerVoice(
    id: 'male_deep',
    gender: SpeakerGender.male,
    pitch: 0.80,
    rate: 0.45,
    baseFrequencyHz: 285.0,
    variantIndex: 0,
  );

  static const SpeakerVoice maleClear = SpeakerVoice(
    id: 'male_clear',
    gender: SpeakerGender.male,
    pitch: 0.92,
    rate: 0.48,
    baseFrequencyHz: 330.0,
    variantIndex: 1,
  );

  static const List<SpeakerVoice> all = [
    femaleCalm,
    femaleClear,
    maleDeep,
    maleClear,
  ];

  static SpeakerVoice byId(String? id) {
    return all.firstWhere(
      (v) => v.id == id,
      orElse: () => femaleCalm,
    );
  }
}
