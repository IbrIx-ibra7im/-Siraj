import 'dart:math';
import 'dart:typed_data';

/// Generates valid PCM RIFF/WAVE audio bytes in memory so every word, letter,
/// and phrase can be stored as a playable binary audio file inside Hive even
/// when the device has never been online.
class WavSynthesizer {
  static const int sampleRate = 16000;

  /// Synthesizes a distinct short audio cue/chime (16-bit mono PCM WAV)
  /// deterministic to [text], [accent] ('us' / 'uk' / 'ar'), and optional [baseFreqOverride].
  static Uint8List synthesizeWordAudio(
    String text, {
    String accent = 'us',
    double? baseFreqOverride,
  }) {
    final normalized = text.trim().toLowerCase();
    final baseFreq = baseFreqOverride ??
        (accent == 'uk' ? 440.0 : (accent == 'ar' ? 392.0 : 415.0));

    // Build 2-3 short syllables based on text hash so each word has a unique signature.
    final hash = normalized.codeUnits.fold<int>(0, (acc, c) => acc * 31 + c);
    final syllableCount = (normalized.length.clamp(2, 10) / 3).ceil();
    final syllableSamples = (sampleRate * 0.14).round();
    final gapSamples = (sampleRate * 0.03).round();
    final totalSamples =
        syllableCount * syllableSamples + (syllableCount - 1) * gapSamples;

    final pcm = Int16List(totalSamples);
    var offset = 0;

    for (var s = 0; s < syllableCount; s++) {
      final semitoneShift = ((hash >> (s * 3)) & 0x7) - 3;
      final freq = baseFreq * pow(2.0, semitoneShift / 12.0);
      for (var i = 0; i < syllableSamples; i++) {
        final t = i / sampleRate;
        // Smooth envelope to avoid clicks.
        final env = sin(pi * i / syllableSamples);
        final sample =
            (sin(2 * pi * freq * t) * 0.55 +
                    sin(2 * pi * (freq * 2) * t) * 0.15) *
                env;
        pcm[offset + i] = (sample * 18000).round().clamp(-32767, 32767);
      }
      offset += syllableSamples;
      if (s < syllableCount - 1) {
        offset += gapSamples;
      }
    }

    return _encodePcm16Wav(pcm, sampleRate);
  }

  static Uint8List _encodePcm16Wav(Int16List samples, int sampleRate) {
    final dataByteLength = samples.length * 2;
    final byteData = ByteData(44 + dataByteLength);

    // RIFF header
    _writeAscii(byteData, 0, 'RIFF');
    byteData.setUint32(4, 36 + dataByteLength, Endian.little);
    _writeAscii(byteData, 8, 'WAVE');

    // fmt chunk
    _writeAscii(byteData, 12, 'fmt ');
    byteData.setUint32(16, 16, Endian.little); // PCM chunk size
    byteData.setUint16(20, 1, Endian.little); // PCM format
    byteData.setUint16(22, 1, Endian.little); // Mono
    byteData.setUint32(24, sampleRate, Endian.little);
    byteData.setUint32(28, sampleRate * 2, Endian.little); // Byte rate
    byteData.setUint16(32, 2, Endian.little); // Block align
    byteData.setUint16(34, 16, Endian.little); // Bits per sample

    // data chunk
    _writeAscii(byteData, 36, 'data');
    byteData.setUint32(40, dataByteLength, Endian.little);

    for (var i = 0; i < samples.length; i++) {
      byteData.setInt16(44 + i * 2, samples[i], Endian.little);
    }

    return byteData.buffer.asUint8List();
  }

  static void _writeAscii(ByteData data, int offset, String value) {
    for (var i = 0; i < value.length; i++) {
      data.setUint8(offset + i, value.codeUnitAt(i));
    }
  }
}
