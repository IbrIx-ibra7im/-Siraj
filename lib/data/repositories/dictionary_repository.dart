import 'package:hive_flutter/hive_flutter.dart';
import 'package:my_app/core/config/supabase_config.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/vocab_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum LookupSource {
  hiveCache,
  supabaseSyncedToHive,
  notFound,
}

class WordLookupResult {
  const WordLookupResult({
    required this.normalizedWord,
    required this.source,
    this.vocab,
  });

  final String normalizedWord;
  final LookupSource source;
  final Vocab? vocab;
}

class DictionaryRepository {
  DictionaryRepository({
    required Box<dynamic> vocabularyBox,
    SupabaseClient? supabaseClient,
  })  : _vocabularyBox = vocabularyBox,
        _supabase = supabaseClient;

  final Box<dynamic> _vocabularyBox;
  final SupabaseClient? _supabase;

  /// Follows the exact 4-step lookup pipeline from Section 5 (Page 12):
  /// 1. Normalize word (lowercase, strip punctuation)
  /// 2. Search Hive local cache
  /// 3. If missing and online, query Supabase and cache in Hive
  /// 4. Otherwise return notFound
  Future<WordLookupResult> lookupWord(
    String rawWord, {
    required bool isOnline,
  }) async {
    final normalized = normalizeLookupWord(rawWord);
    if (normalized.isEmpty) {
      return const WordLookupResult(
        normalizedWord: '',
        source: LookupSource.notFound,
      );
    }

    // Step 2: Search Hive local cache
    for (final raw in _vocabularyBox.values) {
      if (raw is Map) {
        final v = Vocab.fromMap(raw);
        if (normalizeLookupWord(v.wordEn) == normalized) {
          return WordLookupResult(
            normalizedWord: normalized,
            source: LookupSource.hiveCache,
            vocab: v,
          );
        }
      }
    }

    // Step 3: If not in Hive, search Supabase & cache in Hive
    if (isOnline && _supabase != null && SupabaseConfig.isConfigured) {
      try {
        final row = await _supabase
            .from('vocabulary')
            .select('*, examples(*)')
            .ilike('word_en', normalized)
            .maybeSingle();
        if (row != null) {
          final vocab = Vocab.fromMap(row);
          await _vocabularyBox.put(vocab.id, vocab.toMap());
          return WordLookupResult(
            normalizedWord: normalized,
            source: LookupSource.supabaseSyncedToHive,
            vocab: vocab,
          );
        }
      } catch (_) {
        // Offline / network error -> fall through cleanly
      }
    }

    // Step 4: Not found
    return WordLookupResult(
      normalizedWord: normalized,
      source: LookupSource.notFound,
    );
  }

  List<Vocab> searchLocal(String query) {
    final q = normalizeLookupWord(query);
    final all = _vocabularyBox.values
        .whereType<Map>()
        .map((m) => Vocab.fromMap(m))
        .toList();
    if (q.isEmpty) {
      return all.where((v) => !v.id.startsWith('tok-')).toList();
    }
    return all
        .where(
          (v) =>
              v.wordEn.toLowerCase().contains(q) ||
              v.translationAr.contains(query.trim()),
        )
        .toList();
  }

  /// Adds a new custom dictionary entry or updates an existing word in Hive.
  Future<Vocab> saveCustomWord({
    String? id,
    required String wordEn,
    required String translationAr,
    String phonetic = '',
    String pronunciationAr = '',
  }) async {
    final existing = id != null ? _vocabularyBox.get(id) : null;
    final base = existing is Map ? Vocab.fromMap(existing) : null;
    final vocab = Vocab(
      id: base?.id ?? 'custom_${DateTime.now().microsecondsSinceEpoch}',
      lessonId: base?.lessonId ?? 'lesson-custom-dict',
      wordEn: wordEn.trim(),
      translationAr: translationAr.trim(),
      phonetic: phonetic.trim(),
      pronunciationAr: pronunciationAr.trim(),
      audioUsUrl: base?.audioUsUrl,
      audioUkUrl: base?.audioUkUrl,
      silentIdx: base?.silentIdx ?? const [],
      ruleId: base?.ruleId,
      examples: base?.examples ?? const [],
    );
    await _vocabularyBox.put(vocab.id, vocab.toMap());
    return vocab;
  }

  /// Removes a word from the local Hive dictionary box.
  Future<void> deleteWord(String id) async {
    await _vocabularyBox.delete(id);
  }
}
