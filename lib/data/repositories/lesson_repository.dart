import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:my_app/core/config/supabase_config.dart';
import 'package:my_app/data/local/video_seed_data.dart';
import 'package:my_app/data/models/alphabet_letter_model.dart';
import 'package:my_app/data/models/lesson_model.dart';
import 'package:my_app/data/models/question_model.dart';
import 'package:my_app/data/models/silent_letter_model.dart';
import 'package:my_app/data/models/video_lesson_model.dart';
import 'package:my_app/data/models/vocab_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LessonRepository {
  LessonRepository({
    required Box<dynamic> lessonsBox,
    required Box<dynamic> vocabularyBox,
    required Box<dynamic> alphabetBox,
    required Box<dynamic> silentRulesBox,
    required Box<dynamic> questionsBox,
    required Box<dynamic> videosBox,
    SupabaseClient? supabaseClient,
    http.Client? httpClient,
  })  : _lessonsBox = lessonsBox,
        _vocabularyBox = vocabularyBox,
        _alphabetBox = alphabetBox,
        _silentRulesBox = silentRulesBox,
        _questionsBox = questionsBox,
        _videosBox = videosBox,
        _supabase = supabaseClient,
        _httpClient = httpClient ?? http.Client();

  final Box<dynamic> _lessonsBox;
  final Box<dynamic> _vocabularyBox;
  final Box<dynamic> _alphabetBox;
  final Box<dynamic> _silentRulesBox;
  final Box<dynamic> _questionsBox;
  final Box<dynamic> _videosBox;
  final SupabaseClient? _supabase;
  final http.Client _httpClient;

  List<LessonModel> getLessons() {
    final items = _lessonsBox.values
        .whereType<Map>()
        .map((m) => LessonModel.fromMap(m))
        .toList();
    items.sort((a, b) => a.position.compareTo(b.position));
    return items;
  }

  List<Vocab> getVocabulary({String? lessonId, String? kind}) {
    final items = _vocabularyBox.values
        .whereType<Map>()
        .map((m) => Vocab.fromMap(m))
        .where((v) {
      if (lessonId != null && v.lessonId != lessonId) return false;
      if (kind != null && v.kind != kind) return false;
      return true;
    }).toList();
    return items;
  }

  List<AlphabetLetter> getAlphabetLetters() {
    final items = _alphabetBox.values
        .whereType<Map>()
        .map((m) => AlphabetLetter.fromMap(m))
        .toList();
    items.sort((a, b) => a.position.compareTo(b.position));
    return items;
  }

  List<SilentLetterRule> getSilentLetterRules() {
    return _silentRulesBox.values
        .whereType<Map>()
        .map((m) => SilentLetterRule.fromMap(m))
        .toList();
  }

  List<QuizQuestion> getQuestionsForLesson(String lessonId) {
    return _questionsBox.values
        .whereType<Map>()
        .map((m) => QuizQuestion.fromMap(m))
        .where((q) => q.lessonId == lessonId)
        .toList();
  }

  List<VideoLesson> getVideos() {
    final items = _videosBox.values
        .whereType<Map>()
        .map((m) => VideoLesson.fromMap(m))
        .toList();
    items.sort((a, b) => a.index.compareTo(b.index));
    return items;
  }

  /// Refreshes the YouTube playlist entries into Hive when online.
  Future<int> refreshPlaylistFromYouTube({required bool isOnline}) async {
    if (!isOnline) return getVideos().length;
    try {
      final uri = Uri.parse(
        'https://www.youtube.com/watch?v=qFS4nQG39L4&list=${VideoSeedData.playlistId}',
      );
      final resp = await _httpClient.get(uri, headers: const {
        'Accept-Language': 'ar,en;q=0.9',
      }).timeout(const Duration(seconds: 10));

      if (resp.statusCode == 200) {
        final pattern = RegExp(
          r'"playlistPanelVideoRenderer":\{"title":\{"accessibility":\{"accessibilityData":\{"label":"([^"]+)"\}\},"simpleText":"([^"]+)"\}.*?"lengthText":\{.*?"simpleText":"([^"]+)"\}.*?"videoId":"([^"]+)"',
        );
        final matches = pattern.allMatches(resp.body).toList();
        if (matches.isNotEmpty) {
          var idx = 1;
          for (final m in matches) {
            final video = VideoLesson(
              index: idx++,
              title: m.group(2) ?? '',
              duration: m.group(3) ?? '',
              videoId: m.group(4) ?? '',
              playlistId: VideoSeedData.playlistId,
            );
            if (video.videoId.isNotEmpty) {
              await _videosBox.put(video.videoId, video.toMap());
            }
          }
        }
      }
    } catch (_) {
      // Fall back silently to Hive cached videos.
    }
    return getVideos().length;
  }

  /// Syncs remote lessons & vocabulary into Hive when online & Supabase configured.
  Future<void> refreshFromRemoteIfOnline({required bool isOnline}) async {
    if (!isOnline || _supabase == null || !SupabaseConfig.isConfigured) return;
    try {
      final rows = await _supabase
          .from('vocabulary')
          .select('*, examples(*)')
          .limit(200);
      for (final row in rows) {
        final vocab = Vocab.fromMap(row);
        await _vocabularyBox.put(vocab.id, vocab.toMap());
      }
    } catch (_) {
      // Keep working offline from Hive cache.
    }
  }
}
