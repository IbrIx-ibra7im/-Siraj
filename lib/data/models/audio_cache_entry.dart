class AudioCacheEntry {
  const AudioCacheEntry({
    required this.key,
    required this.text,
    required this.lang,
    required this.accent,
    required this.mimeType,
    required this.byteLength,
    required this.source,
    required this.cachedAtIso,
  });

  final String key;
  final String text;
  final String lang; // 'en' | 'ar'
  final String accent; // 'us' | 'uk' | 'sa'
  final String mimeType;
  final int byteLength;
  final String source; // 'downloaded' | 'offline_wav'
  final String cachedAtIso;

  Map<String, dynamic> toMap() => {
        'key': key,
        'text': text,
        'lang': lang,
        'accent': accent,
        'mime_type': mimeType,
        'byte_length': byteLength,
        'source': source,
        'cached_at': cachedAtIso,
      };

  factory AudioCacheEntry.fromMap(Map<dynamic, dynamic> map) {
    return AudioCacheEntry(
      key: map['key'] as String,
      text: (map['text'] as String?) ?? '',
      lang: (map['lang'] as String?) ?? 'en',
      accent: (map['accent'] as String?) ?? 'us',
      mimeType: (map['mime_type'] as String?) ?? 'audio/wav',
      byteLength: (map['byte_length'] as num?)?.toInt() ?? 0,
      source: (map['source'] as String?) ?? 'offline_wav',
      cachedAtIso: (map['cached_at'] as String?) ?? '',
    );
  }
}
