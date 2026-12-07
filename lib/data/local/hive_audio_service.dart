import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:my_app/core/utils/wav_synthesizer.dart';
import 'package:my_app/data/local/offline_seed_data.dart';
import 'package:my_app/data/models/audio_cache_entry.dart';
import 'package:my_app/data/models/speaker_voice.dart';

enum AudioPlaybackOrigin {
  hiveDownloadedFile,
  hiveOfflineWavWithTts,
  hiveOfflineWavOnly,
  ttsFallback,
}

class AudioPlaybackResult {
  const AudioPlaybackResult({
    required this.key,
    required this.origin,
    required this.cachedInHive,
    required this.byteLength,
  });

  final String key;
  final AudioPlaybackOrigin origin;
  final bool cachedInHive;
  final int byteLength;
}

class AudioCacheStats {
  const AudioCacheStats({
    required this.fileCount,
    required this.totalBytes,
  });

  final int fileCount;
  final int totalBytes;

  String get totalKbFormatted => (totalBytes / 1024).toStringAsFixed(1);
}

abstract class TtsEngine {
  Future<bool> isLanguageAvailable(String locale);
  Future<void> setLanguage(String locale);
  Future<void> configureVoice({
    required String locale,
    required SpeakerVoice voice,
    bool slow = false,
  }) async {}
  Future<void> speak(String text);
  Future<void> stop();
}

class FlutterTtsEngine implements TtsEngine {
  FlutterTtsEngine() : _tts = FlutterTts();

  final FlutterTts _tts;

  static const _femaleHints = [
    'female',
    'woman',
    'girl',
    'samantha',
    'karen',
    'zira',
    'aria',
    'jenny',
    'fiona',
    'serena',
    'victoria',
    'susan',
    'libby',
    'sonia',
    'hoda',
    'salma',
    'amira',
    'laila',
    'sara',
    '-f-',
    '_f_',
    '-sfg',
    '-tpf',
    '-tpc',
    '-iom',
  ];

  static const _maleHints = [
    'male',
    'man',
    'boy',
    'daniel',
    'david',
    'alex',
    'guy',
    'ryan',
    'george',
    'oliver',
    'mark',
    'thomas',
    'tariq',
    'majed',
    'naayf',
    '-m-',
    '_m_',
    '-iol',
    '-iob',
    '-tpd',
  ];

  @override
  Future<bool> isLanguageAvailable(String locale) async {
    try {
      final result = await _tts.isLanguageAvailable(locale);
      if (result is bool) return result;
      if (result is int) return result == 1;
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> setLanguage(String locale) async {
    await _tts.setLanguage(locale);
  }

  @override
  Future<void> configureVoice({
    required String locale,
    required SpeakerVoice voice,
    bool slow = false,
  }) async {
    try {
      await _tts.setPitch(voice.pitch);
      await _tts.setSpeechRate(slow ? 0.28 : voice.rate);
      final rawVoices = await _tts.getVoices;
      if (rawVoices is List) {
        final langPrefix = locale.split('-').first.toLowerCase();
        final matching = rawVoices.whereType<Map>().where((v) {
          final vLocale = (v['locale'] ?? '').toString().toLowerCase();
          return vLocale.startsWith(langPrefix);
        }).toList();

        if (matching.isNotEmpty) {
          final hints = voice.isFemale ? _femaleHints : _maleHints;
          final gendered = matching.where((v) {
            final name = (v['name'] ?? '').toString().toLowerCase();
            final gender = (v['gender'] ?? '').toString().toLowerCase();
            if (voice.isFemale && gender == 'female') return true;
            if (!voice.isFemale && gender == 'male') return true;
            return hints.any((h) => name.contains(h));
          }).toList();

          final pool = gendered.isNotEmpty ? gendered : matching;
          final chosen = pool[voice.variantIndex % pool.length];
          final name = chosen['name']?.toString();
          final vLocale = chosen['locale']?.toString();
          if (name != null && vLocale != null) {
            await _tts.setVoice({'name': name, 'locale': vLocale});
          }
        }
      }
    } catch (_) {
      // Fallback safely to pitch/rate only if device does not expose voices.
    }
  }

  @override
  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
  }
}

abstract class BinaryAudioPlayer {
  Future<void> playBytes(Uint8List bytes);
  Future<void> stop();
}

class AudioPlayersBinaryPlayer implements BinaryAudioPlayer {
  AudioPlayersBinaryPlayer() : _player = AudioPlayer();

  final AudioPlayer _player;

  @override
  Future<void> playBytes(Uint8List bytes) async {
    await _player.stop();
    await _player.play(BytesSource(bytes));
  }

  @override
  Future<void> stop() async {
    await _player.stop();
  }
}

/// Manages local audio file persistence inside Hive (`audio_files_box` & `audio_meta_box`)
/// and playback for both online and offline modes.
class HiveAudioService {
  HiveAudioService({
    required Box<Uint8List> audioFilesBox,
    required Box<dynamic> audioMetaBox,
    TtsEngine? ttsEngine,
    BinaryAudioPlayer? binaryPlayer,
    http.Client? httpClient,
  })  : _audioFilesBox = audioFilesBox,
        _audioMetaBox = audioMetaBox,
        _tts = ttsEngine ?? FlutterTtsEngine(),
        _binaryPlayer = binaryPlayer ?? AudioPlayersBinaryPlayer(),
        _httpClient = httpClient ?? http.Client();

  final Box<Uint8List> _audioFilesBox;
  final Box<dynamic> _audioMetaBox;
  final TtsEngine _tts;
  final BinaryAudioPlayer _binaryPlayer;
  final http.Client _httpClient;
  SpeakerVoice activeVoice = SpeakerVoice.femaleCalm;
  bool slowSpeed = false;

  static String buildKey({
    required String lang,
    required String accent,
    required String text,
    String voiceId = '',
  }) {
    final normalized = text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '_');
    if (voiceId.isEmpty) {
      return '${lang}_$accent:$normalized';
    }
    return '${lang}_${accent}_$voiceId:$normalized';
  }

  bool hasCachedAudio({
    required String lang,
    required String accent,
    required String text,
  }) {
    final key = buildKey(lang: lang, accent: accent, text: text);
    return _audioFilesBox.containsKey(key);
  }

  AudioCacheEntry? getMeta(String key) {
    final raw = _audioMetaBox.get(key);
    if (raw is Map) {
      return AudioCacheEntry.fromMap(raw);
    }
    return null;
  }

  AudioCacheStats getStats() {
    var total = 0;
    for (final key in _audioFilesBox.keys) {
      final bytes = _audioFilesBox.get(key);
      if (bytes != null) {
        total += bytes.length;
      }
    }
    return AudioCacheStats(
      fileCount: _audioFilesBox.length,
      totalBytes: total,
    );
  }

  Future<AudioCacheEntry> cacheAudioFile({
    required String text,
    required String lang,
    required String accent,
    String? remoteUrl,
    bool isOnline = true,
    SpeakerVoice? voice,
  }) async {
    final effectiveVoice = voice ?? activeVoice;
    final key = buildKey(
      lang: lang,
      accent: accent,
      text: text,
      voiceId: voice == null ? '' : effectiveVoice.id,
    );
    final existingBytes = _audioFilesBox.get(key);
    final existingMeta = getMeta(key);
    if (existingBytes != null &&
        existingMeta != null &&
        (existingMeta.source == 'downloaded' || !isOnline || remoteUrl == null)) {
      return existingMeta;
    }

    Uint8List? bytes;
    var source = 'offline_wav';
    var mimeType = 'audio/wav';

    if (isOnline && remoteUrl != null && remoteUrl.startsWith('http')) {
      try {
        final response = await _httpClient
            .get(Uri.parse(remoteUrl))
            .timeout(const Duration(seconds: 6));
        if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
          bytes = response.bodyBytes;
          source = 'downloaded';
          mimeType = remoteUrl.endsWith('.mp3') ? 'audio/mpeg' : 'audio/wav';
        }
      } catch (_) {
        // Fall through to offline WAV generation.
      }
    }

    bytes ??= WavSynthesizer.synthesizeWordAudio(
      text,
      accent: accent,
      baseFreqOverride: effectiveVoice.baseFrequencyHz,
    );

    final entry = AudioCacheEntry(
      key: key,
      text: text,
      lang: lang,
      accent: accent,
      mimeType: mimeType,
      byteLength: bytes.length,
      source: source,
      cachedAtIso: DateTime.now().toIso8601String(),
    );

    await _audioFilesBox.put(key, bytes);
    await _audioMetaBox.put(key, entry.toMap());
    return entry;
  }

  Future<AudioPlaybackResult> speakEnglish(
    String text, {
    required bool british,
    String? remoteUrl,
    bool isOnline = true,
    SpeakerVoice? voice,
    bool? slow,
  }) async {
    final accent = british ? 'uk' : 'us';
    final locale = british ? 'en-GB' : 'en-US';
    return _playOrSpeak(
      text: text,
      lang: 'en',
      accent: accent,
      ttsLocale: locale,
      remoteUrl: remoteUrl,
      isOnline: isOnline,
      voice: voice ?? activeVoice,
      slow: slow ?? slowSpeed,
    );
  }

  /// Plays a sequence of phonetic parts followed by the full blended word.
  Future<void> speakWordBlendingSequence({
    required List<String> partSounds,
    required String fullWord,
    required bool british,
    bool isOnline = true,
  }) async {
    for (final sound in partSounds) {
      if (sound.trim().isEmpty) continue;
      await speakEnglish(
        sound,
        british: british,
        isOnline: isOnline,
        slow: true,
      );
      await Future<void>.delayed(const Duration(milliseconds: 550));
    }
    await Future<void>.delayed(const Duration(milliseconds: 250));
    await speakEnglish(
      fullWord,
      british: british,
      isOnline: isOnline,
    );
  }

  Future<AudioPlaybackResult> speakArabicExplanation(
    String text, {
    String? remoteUrl,
    bool isOnline = true,
    SpeakerVoice? voice,
  }) async {
    return _playOrSpeak(
      text: text,
      lang: 'ar',
      accent: 'sa',
      ttsLocale: 'ar-SA',
      remoteUrl: remoteUrl,
      isOnline: isOnline,
      voice: voice ?? activeVoice,
      slow: false,
    );
  }

  Future<AudioPlaybackResult> _playOrSpeak({
    required String text,
    required String lang,
    required String accent,
    required String ttsLocale,
    String? remoteUrl,
    required bool isOnline,
    required SpeakerVoice voice,
    required bool slow,
  }) async {
    final key = buildKey(lang: lang, accent: accent, text: text);
    final existingBytes = _audioFilesBox.get(key);
    final existingMeta = getMeta(key);

    // 1. If a real downloaded audio file is already stored in Hive, play it directly offline!
    if (existingBytes != null && existingMeta?.source == 'downloaded') {
      try {
        await _binaryPlayer.playBytes(existingBytes);
        return AudioPlaybackResult(
          key: key,
          origin: AudioPlaybackOrigin.hiveDownloadedFile,
          cachedInHive: true,
          byteLength: existingBytes.length,
        );
      } catch (e) {
        debugPrint('Binary audio playback error: $e');
      }
    }

    // 2. Check TTS availability (per PDF p.13 recommendation) and speak immediately with selected voice & speed.
    var ttsPlayed = false;
    try {
      final available = await _tts.isLanguageAvailable(ttsLocale);
      if (available) {
        await _tts.setLanguage(ttsLocale);
        await _tts.configureVoice(
          locale: ttsLocale,
          voice: voice,
          slow: slow,
        );
        await _tts.speak(text);
        ttsPlayed = true;
      }
    } catch (_) {
      ttsPlayed = false;
    }

    // 3. Ensure the audio entry is cached locally in Hive for offline use.
    final entry = await cacheAudioFile(
      text: text,
      lang: lang,
      accent: accent,
      remoteUrl: remoteUrl,
      isOnline: isOnline,
      voice: voice,
    );
    final voiceKey = buildKey(
      lang: lang,
      accent: accent,
      text: text,
      voiceId: voice.id,
    );
    final bytes = _audioFilesBox.get(voiceKey) ?? _audioFilesBox.get(key);

    if (ttsPlayed) {
      return AudioPlaybackResult(
        key: key,
        origin: AudioPlaybackOrigin.hiveOfflineWavWithTts,
        cachedInHive: bytes != null,
        byteLength: bytes?.length ?? entry.byteLength,
      );
    }

    // 4. Offline fallback: play the Hive-stored WAV bytes directly via audioplayers.
    if (bytes != null) {
      try {
        await _binaryPlayer.playBytes(bytes);
      } catch (_) {}
      return AudioPlaybackResult(
        key: key,
        origin: AudioPlaybackOrigin.hiveOfflineWavOnly,
        cachedInHive: true,
        byteLength: bytes.length,
      );
    }

    return AudioPlaybackResult(
      key: key,
      origin: AudioPlaybackOrigin.ttsFallback,
      cachedInHive: false,
      byteLength: 0,
    );
  }

  /// Pre-caches all core lesson vocabulary and alphabet audio files (both US & UK)
  /// into Hive so every word has a local audio file when offline.
  Future<int> preloadAllOfflineAudio({bool isOnline = false}) async {
    var count = 0;

    for (final vocab in OfflineSeedData.vocabularyItems()) {
      await cacheAudioFile(
        text: vocab.wordEn,
        lang: 'en',
        accent: 'us',
        remoteUrl: vocab.audioUsUrl,
        isOnline: isOnline,
      );
      await cacheAudioFile(
        text: vocab.wordEn,
        lang: 'en',
        accent: 'uk',
        remoteUrl: vocab.audioUkUrl,
        isOnline: isOnline,
      );
      count += 2;
    }

    for (final letter in OfflineSeedData.alphabetLetters()) {
      await cacheAudioFile(
        text: letter.upper,
        lang: 'en',
        accent: 'us',
        remoteUrl: letter.audioUsUrl,
        isOnline: isOnline,
      );
      await cacheAudioFile(
        text: letter.upper,
        lang: 'en',
        accent: 'uk',
        remoteUrl: letter.audioUkUrl,
        isOnline: isOnline,
      );
      count += 2;
    }

    for (final lesson in OfflineSeedData.lessons()) {
      final ar = lesson.translations['ar']?.explanation;
      if (ar != null && ar.isNotEmpty) {
        await cacheAudioFile(
          text: ar,
          lang: 'ar',
          accent: 'sa',
          isOnline: isOnline,
        );
        count += 1;
      }
    }

    return count;
  }

  Future<void> clearCache() async {
    await _audioFilesBox.clear();
    await _audioMetaBox.clear();
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
    try {
      await _binaryPlayer.stop();
    } catch (_) {}
  }
}
