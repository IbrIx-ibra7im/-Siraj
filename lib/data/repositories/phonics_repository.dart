import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:my_app/core/config/supabase_config.dart';
import 'package:my_app/data/models/phonics_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Manages Phonics & Reading curriculum stored offline in Hive (`phonics_box`)
/// with support for remote JSON / Supabase updates without releasing a new app version.
class PhonicsRepository {
  PhonicsRepository({
    required Box<dynamic> phonicsBox,
    SupabaseClient? supabaseClient,
    http.Client? httpClient,
    this.owner = 'IbrIx-ibra7im',
    this.repo = '-Siraj',
  })  : _phonicsBox = phonicsBox,
        _supabase = supabaseClient,
        _httpClient = httpClient ?? http.Client();

  final Box<dynamic> _phonicsBox;
  final SupabaseClient? _supabase;
  final http.Client _httpClient;
  final String owner;
  final String repo;

  List<PhonicsLevel> getLevels() {
    final raw = (_phonicsBox.get('levels') as List?) ?? const [];
    final items =
        raw.whereType<Map>().map((m) => PhonicsLevel.fromMap(m)).toList();
    items.sort((a, b) => a.levelNumber.compareTo(b.levelNumber));
    return items;
  }

  List<PhonicsVowelItem> getVowels() {
    final raw = (_phonicsBox.get('vowels') as List?) ?? const [];
    return raw.whereType<Map>().map((m) => PhonicsVowelItem.fromMap(m)).toList();
  }

  List<PhonicsConsonantItem> getConsonants() {
    final raw = (_phonicsBox.get('consonants') as List?) ?? const [];
    return raw
        .whereType<Map>()
        .map((m) => PhonicsConsonantItem.fromMap(m))
        .toList();
  }

  List<PhonicsSyllable> getSyllables() {
    final raw = (_phonicsBox.get('syllables') as List?) ?? const [];
    return raw.whereType<Map>().map((m) => PhonicsSyllable.fromMap(m)).toList();
  }

  PhonicsSyllable? findSyllable(String consonant, String vowel) {
    for (final s in getSyllables()) {
      if (s.consonant == consonant && s.vowel == vowel) return s;
    }
    return null;
  }

  List<WordBuildingItem> getWordBuildingItems({int? levelNumber}) {
    final raw = (_phonicsBox.get('word_building') as List?) ?? const [];
    return raw
        .whereType<Map>()
        .map((m) => WordBuildingItem.fromMap(m))
        .where((w) => levelNumber == null || w.levelNumber == levelNumber)
        .toList();
  }

  List<PhonicsSentenceItem> getSentences() {
    final raw = (_phonicsBox.get('sentences') as List?) ?? const [];
    return raw
        .whereType<Map>()
        .map((m) => PhonicsSentenceItem.fromMap(m))
        .toList();
  }

  /// Syncs remote phonics updates from Supabase (if configured) or GitHub JSON into Hive.
  Future<bool> syncRemotePhonics({required bool isOnline}) async {
    if (!isOnline) return false;

    if (_supabase != null && SupabaseConfig.isConfigured) {
      try {
        final levels = await _supabase.from('learning_levels').select();
        if (levels.isNotEmpty) {
          await _phonicsBox.put('levels', levels);
        }
        final syllables = await _supabase.from('phonics_syllables').select();
        if (syllables.isNotEmpty) {
          await _phonicsBox.put('syllables', syllables);
        }
        final words = await _supabase.from('word_building_items').select();
        if (words.isNotEmpty) {
          await _phonicsBox.put('word_building', words);
        }
        return true;
      } catch (_) {}
    }

    try {
      final uri = Uri.parse(
        'https://raw.githubusercontent.com/$owner/$repo/main/phonics_content.json',
      );
      final resp =
          await _httpClient.get(uri).timeout(const Duration(seconds: 8));
      if (resp.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(resp.bodyBytes));
        if (decoded is Map) {
          for (final key in [
            'levels',
            'vowels',
            'consonants',
            'syllables',
            'word_building',
            'sentences',
          ]) {
            if (decoded[key] is List) {
              await _phonicsBox.put(key, decoded[key]);
            }
          }
          return true;
        }
      }
    } catch (_) {}

    return false;
  }
}
