class SilentRuleTranslation {
  const SilentRuleTranslation({
    required this.ruleId,
    required this.locale,
    required this.condition,
    required this.reason,
    required this.exceptions,
  });

  final String ruleId;
  final String locale;
  final String condition;
  final String reason;
  final String exceptions;

  Map<String, dynamic> toMap() => {
        'rule_id': ruleId,
        'locale': locale,
        'condition': condition,
        'reason': reason,
        'exceptions': exceptions,
      };

  factory SilentRuleTranslation.fromMap(Map<dynamic, dynamic> map) {
    return SilentRuleTranslation(
      ruleId: map['rule_id'] as String,
      locale: map['locale'] as String,
      condition: map['condition'] as String,
      reason: (map['reason'] as String?) ?? '',
      exceptions: (map['exceptions'] as String?) ?? '—',
    );
  }
}

class SilentLetterRule {
  const SilentLetterRule({
    required this.id,
    required this.pattern,
    required this.silentLetter,
    required this.position,
    required this.examples,
    required this.translations,
  });

  final String id;
  final String pattern;
  final String silentLetter;
  final String position; // 'start' | 'middle' | 'end'
  final List<String> examples;
  final Map<String, SilentRuleTranslation> translations;

  SilentRuleTranslation translationFor(String locale) {
    return translations[locale] ??
        translations['en'] ??
        translations.values.first;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'pattern': pattern,
        'silent_letter': silentLetter,
        'position': position,
        'examples': examples,
        'translations':
            translations.map((k, v) => MapEntry(k, v.toMap())),
      };

  factory SilentLetterRule.fromMap(Map<dynamic, dynamic> map) {
    final rawTranslations =
        (map['translations'] as Map?) ?? <dynamic, dynamic>{};
    final translations = <String, SilentRuleTranslation>{};
    for (final entry in rawTranslations.entries) {
      translations[entry.key as String] =
          SilentRuleTranslation.fromMap(entry.value as Map<dynamic, dynamic>);
    }
    return SilentLetterRule(
      id: map['id'] as String,
      pattern: map['pattern'] as String,
      silentLetter: map['silent_letter'] as String,
      position: map['position'] as String,
      examples: ((map['examples'] as List?) ?? const [])
          .map((e) => e as String)
          .toList(),
      translations: translations,
    );
  }
}
