import 'dart:async';
import 'dart:ui';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:my_app/core/config/supabase_config.dart';
import 'package:my_app/data/local/hive_audio_service.dart';
import 'package:my_app/data/local/hive_boxes.dart';
import 'package:my_app/data/models/app_notification.dart';
import 'package:my_app/data/models/speaker_voice.dart';
import 'package:my_app/data/models/user_profile_model.dart';
import 'package:my_app/data/models/video_word_note.dart';
import 'package:my_app/data/repositories/dictionary_repository.dart';
import 'package:my_app/data/repositories/lesson_repository.dart';
import 'package:my_app/data/repositories/phonics_repository.dart';
import 'package:my_app/data/repositories/profile_repository.dart';
import 'package:my_app/data/services/notification_service.dart';
import 'package:my_app/data/services/update_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final settingsBoxProvider = Provider<Box<dynamic>>((ref) => HiveBoxes.settings);

final supabaseClientProvider = Provider<SupabaseClient?>((ref) {
  if (!SupabaseConfig.isConfigured) return null;
  try {
    return Supabase.instance.client;
  } catch (_) {
    return null;
  }
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(
    settingsBox: ref.read(settingsBoxProvider),
    accountsBox: HiveBoxes.accounts,
    syncQueueBox: HiveBoxes.syncQueue,
    supabaseClient: ref.read(supabaseClientProvider),
  );
});

final lessonRepositoryProvider = Provider<LessonRepository>((ref) {
  return LessonRepository(
    lessonsBox: HiveBoxes.lessons,
    vocabularyBox: HiveBoxes.vocabulary,
    alphabetBox: HiveBoxes.alphabet,
    silentRulesBox: HiveBoxes.silentRules,
    questionsBox: HiveBoxes.questions,
    videosBox: HiveBoxes.videos,
    supabaseClient: ref.read(supabaseClientProvider),
  );
});

final dictionaryRepositoryProvider = Provider<DictionaryRepository>((ref) {
  return DictionaryRepository(
    vocabularyBox: HiveBoxes.vocabulary,
    supabaseClient: ref.read(supabaseClientProvider),
  );
});

final phonicsRepositoryProvider = Provider<PhonicsRepository>((ref) {
  return PhonicsRepository(
    phonicsBox: HiveBoxes.phonics,
    supabaseClient: ref.read(supabaseClientProvider),
  );
});

final hiveAudioServiceProvider = Provider<HiveAudioService>((ref) {
  final svc = HiveAudioService(
    audioFilesBox: HiveBoxes.audioFiles,
    audioMetaBox: HiveBoxes.audioMeta,
  );
  final savedVoiceId =
      ref.read(settingsBoxProvider).get('speaker_voice_id') as String?;
  svc.activeVoice = SpeakerVoice.byId(savedVoiceId);
  return svc;
});

/// Tracks device connectivity + user-controlled offline test toggle.
class ConnectivityController extends StateNotifier<bool> {
  ConnectivityController(this._box, {bool listenPlatform = true})
      : super(_initialOnline(_box)) {
    if (listenPlatform) {
      _listenConnectivity();
    }
  }

  final Box<dynamic> _box;
  StreamSubscription<List<ConnectivityResult>>? _sub;
  bool _deviceHasNetwork = true;

  static bool _initialOnline(Box<dynamic> box) {
    final simulatedOffline = (box.get('simulate_offline') as bool?) ?? false;
    return !simulatedOffline;
  }

  bool get simulatedOffline =>
      (_box.get('simulate_offline') as bool?) ?? false;

  void _listenConnectivity() {
    try {
      _sub = Connectivity().onConnectivityChanged.listen((results) {
        _deviceHasNetwork =
            results.any((r) => r != ConnectivityResult.none);
        state = _deviceHasNetwork && !simulatedOffline;
      });
    } catch (_) {
      // Platform plugin may not be registered in widget tests.
    }
  }

  Future<void> setSimulatedOffline(bool offline) async {
    await _box.put('simulate_offline', offline);
    state = _deviceHasNetwork && !offline;
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final isOnlineProvider =
    StateNotifierProvider<ConnectivityController, bool>((ref) {
  return ConnectivityController(ref.read(settingsBoxProvider));
});

/// Required LocaleController per Section 8.4 (Page 15):
/// - First launch reads `PlatformDispatcher.instance.locale.languageCode`
/// - `setLocale` updates state immediately, saves to Hive, and syncs to Supabase
class LocaleController extends StateNotifier<Locale> {
  LocaleController(this._box, this._repo, this._isOnline)
      : super(_initial(_box));

  final Box<dynamic> _box;
  final ProfileRepository _repo;
  final bool Function() _isOnline;

  static Locale _initial(Box<dynamic> box) {
    final saved = box.get('locale') as String?;
    if (saved != null) return Locale(saved);
    final device = PlatformDispatcher.instance.locale.languageCode;
    return Locale(device == 'ar' ? 'ar' : 'en');
  }

  static String detectedDeviceLanguageCode() {
    final device = PlatformDispatcher.instance.locale.languageCode;
    return device == 'ar' ? 'ar' : 'en';
  }

  Future<void> setLocale(String code) async {
    state = Locale(code); // 1) instant UI rebuild
    await _box.put('locale', code); // 2) local Hive persistence
    await _repo.updateLocale(code, isOnline: _isOnline()); // 3) sync to Supabase
  }

  void applyFromProfile(String code) {
    state = Locale(code);
    _box.put('locale', code);
  }
}

final localeProvider =
    StateNotifierProvider<LocaleController, Locale>((ref) {
  return LocaleController(
    ref.read(settingsBoxProvider),
    ref.read(profileRepositoryProvider),
    () => ref.read(isOnlineProvider),
  );
});

class AudioAndLearningSettings {
  const AudioAndLearningSettings({
    required this.explanationLang,
    required this.audioLang,
    required this.accent,
    required this.speakerVoiceId,
    required this.readArabicAloud,
    required this.showPronunciation,
    required this.showTranslation,
    this.slowAudioMode = false,
  });

  final String explanationLang; // 'ar' | 'en'
  final String audioLang; // 'ar' | 'en'
  final String accent; // 'us' | 'uk'
  final String speakerVoiceId;
  final bool readArabicAloud;
  final bool showPronunciation;
  final bool showTranslation;
  final bool slowAudioMode;

  bool get isBritish => accent == 'uk';
  SpeakerVoice get speakerVoice => SpeakerVoice.byId(speakerVoiceId);

  AudioAndLearningSettings copyWith({
    String? explanationLang,
    String? audioLang,
    String? accent,
    String? speakerVoiceId,
    bool? readArabicAloud,
    bool? showPronunciation,
    bool? showTranslation,
    bool? slowAudioMode,
  }) {
    return AudioAndLearningSettings(
      explanationLang: explanationLang ?? this.explanationLang,
      audioLang: audioLang ?? this.audioLang,
      accent: accent ?? this.accent,
      speakerVoiceId: speakerVoiceId ?? this.speakerVoiceId,
      readArabicAloud: readArabicAloud ?? this.readArabicAloud,
      showPronunciation: showPronunciation ?? this.showPronunciation,
      showTranslation: showTranslation ?? this.showTranslation,
      slowAudioMode: slowAudioMode ?? this.slowAudioMode,
    );
  }
}

class LearningSettingsController
    extends StateNotifier<AudioAndLearningSettings> {
  LearningSettingsController(
    this._box,
    this._repo,
    this._isOnline,
    this._onVoiceChanged,
    this._onSlowChanged,
  ) : super(_load(_box)) {
    _onVoiceChanged(state.speakerVoice);
    _onSlowChanged(state.slowAudioMode);
  }

  final Box<dynamic> _box;
  final ProfileRepository _repo;
  final bool Function() _isOnline;
  final void Function(SpeakerVoice) _onVoiceChanged;
  final void Function(bool) _onSlowChanged;

  static AudioAndLearningSettings _load(Box<dynamic> box) {
    final defaultLang = (box.get('locale') as String?) ??
        LocaleController.detectedDeviceLanguageCode();
    return AudioAndLearningSettings(
      explanationLang:
          (box.get('explanation_lang') as String?) ?? defaultLang,
      audioLang: (box.get('audio_lang') as String?) ?? 'en',
      accent: (box.get('accent') as String?) ?? 'us',
      speakerVoiceId:
          (box.get('speaker_voice_id') as String?) ?? SpeakerVoice.femaleCalm.id,
      readArabicAloud: (box.get('read_arabic_aloud') as bool?) ?? true,
      showPronunciation: (box.get('show_pronunciation') as bool?) ?? true,
      showTranslation: (box.get('show_translation') as bool?) ?? true,
      slowAudioMode: (box.get('slow_audio_mode') as bool?) ?? false,
    );
  }

  Future<void> setExplanationLang(String lang) async {
    state = state.copyWith(explanationLang: lang);
    await _box.put('explanation_lang', lang);
    await _repo.updateAudioSettings(
        explanationLang: lang, isOnline: _isOnline());
  }

  Future<void> setAudioLang(String lang) async {
    state = state.copyWith(audioLang: lang);
    await _box.put('audio_lang', lang);
    await _repo.updateAudioSettings(audioLang: lang, isOnline: _isOnline());
  }

  Future<void> setAccent(String accent) async {
    state = state.copyWith(accent: accent);
    await _box.put('accent', accent);
    await _repo.updateAudioSettings(accent: accent, isOnline: _isOnline());
  }

  Future<void> setSpeakerVoice(String voiceId) async {
    final voice = SpeakerVoice.byId(voiceId);
    state = state.copyWith(speakerVoiceId: voice.id);
    _onVoiceChanged(voice);
    await _box.put('speaker_voice_id', voice.id);
  }

  Future<void> setReadArabicAloud(bool enabled) async {
    state = state.copyWith(readArabicAloud: enabled);
    await _box.put('read_arabic_aloud', enabled);
  }

  Future<void> setShowPronunciation(bool show) async {
    state = state.copyWith(showPronunciation: show);
    await _box.put('show_pronunciation', show);
  }

  Future<void> setShowTranslation(bool show) async {
    state = state.copyWith(showTranslation: show);
    await _box.put('show_translation', show);
  }

  Future<void> setSlowAudioMode(bool slow) async {
    state = state.copyWith(slowAudioMode: slow);
    _onSlowChanged(slow);
    await _box.put('slow_audio_mode', slow);
  }

  void applyFromProfile(UserProfile profile) {
    state = state.copyWith(
      explanationLang: profile.explanationLang,
      audioLang: profile.audioLang,
      accent: profile.accent,
    );
    _box.put('explanation_lang', profile.explanationLang);
    _box.put('audio_lang', profile.audioLang);
    _box.put('accent', profile.accent);
  }
}

final learningSettingsProvider = StateNotifierProvider<
    LearningSettingsController, AudioAndLearningSettings>((ref) {
  final audio = ref.read(hiveAudioServiceProvider);
  return LearningSettingsController(
    ref.read(settingsBoxProvider),
    ref.read(profileRepositoryProvider),
    () => ref.read(isOnlineProvider),
    (voice) => audio.activeVoice = voice,
    (slow) => audio.slowSpeed = slow,
  );
});

class UserSessionController extends StateNotifier<UserProfile> {
  UserSessionController(this._repo, this._ref)
      : super(_repo.getCurrentProfile());

  final ProfileRepository _repo;
  final Ref _ref;

  void refresh() {
    state = _repo.getCurrentProfile();
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final profile = await _repo.signIn(
      email: email,
      password: password,
      isOnline: _ref.read(isOnlineProvider),
    );
    state = profile;
    // Apply account's saved language & audio preferences immediately (PDF p.13, p.16 #5)
    _ref.read(localeProvider.notifier).applyFromProfile(profile.uiLocale);
    _ref.read(learningSettingsProvider.notifier).applyFromProfile(profile);
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final currentLocale = _ref.read(localeProvider).languageCode;
    final profile = await _repo.signUp(
      email: email,
      password: password,
      displayName: displayName,
      currentLocale: currentLocale,
      isOnline: _ref.read(isOnlineProvider),
    );
    state = profile;
  }

  Future<void> continueAsGuest() async {
    final currentLocale = _ref.read(localeProvider).languageCode;
    state = await _repo.continueAsGuest(currentLocale);
  }

  Future<void> signOut() async {
    await _repo.signOut();
    state = _repo.getCurrentProfile();
  }

  Future<bool> syncPending() async {
    final ok = await _repo.flushSyncQueue(
      isOnline: _ref.read(isOnlineProvider),
    );
    state = _repo.getCurrentProfile();
    return ok;
  }
}

final userProfileProvider =
    StateNotifierProvider<UserSessionController, UserProfile>((ref) {
  return UserSessionController(ref.read(profileRepositoryProvider), ref);
});

class ProgressState {
  const ProgressState({
    required this.dailyProgressPercent,
    required this.completedLessonIds,
    required this.quizzesPassed,
    required this.wordsPracticed,
    required this.xpTotal,
    required this.watchedVideoIds,
    this.unlockedLevel = 1,
    this.completedLevels = const [],
  });

  final int dailyProgressPercent;
  final List<String> completedLessonIds;
  final int quizzesPassed;
  final int wordsPracticed;
  final int xpTotal;
  final List<String> watchedVideoIds;
  final int unlockedLevel;
  final List<int> completedLevels;

  bool isLevelUnlocked(int levelNumber) => levelNumber <= unlockedLevel;
  bool isLevelCompleted(int levelNumber) =>
      completedLevels.contains(levelNumber);

  ProgressState copyWith({
    int? dailyProgressPercent,
    List<String>? completedLessonIds,
    int? quizzesPassed,
    int? wordsPracticed,
    int? xpTotal,
    List<String>? watchedVideoIds,
    int? unlockedLevel,
    List<int>? completedLevels,
  }) {
    return ProgressState(
      dailyProgressPercent: dailyProgressPercent ?? this.dailyProgressPercent,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      quizzesPassed: quizzesPassed ?? this.quizzesPassed,
      wordsPracticed: wordsPracticed ?? this.wordsPracticed,
      xpTotal: xpTotal ?? this.xpTotal,
      watchedVideoIds: watchedVideoIds ?? this.watchedVideoIds,
      unlockedLevel: unlockedLevel ?? this.unlockedLevel,
      completedLevels: completedLevels ?? this.completedLevels,
    );
  }
}

class ProgressController extends StateNotifier<ProgressState> {
  ProgressController(this._box) : super(_load(_box));

  final Box<dynamic> _box;

  static ProgressState _load(Box<dynamic> box) {
    return ProgressState(
      dailyProgressPercent: (box.get('daily_progress') as int?) ?? 35,
      completedLessonIds: ((box.get('completed_lessons') as List?) ?? const [])
          .cast<String>(),
      quizzesPassed: (box.get('quizzes_passed') as int?) ?? 1,
      wordsPracticed: (box.get('words_practiced') as int?) ?? 12,
      xpTotal: (box.get('xp_total') as int?) ?? 90,
      watchedVideoIds: ((box.get('watched_videos') as List?) ?? const [])
          .cast<String>(),
      unlockedLevel: (box.get('unlocked_level') as int?) ?? 1,
      completedLevels: ((box.get('completed_levels') as List?) ?? const [])
          .map((e) => (e as num).toInt())
          .toList(),
    );
  }

  Future<void> addDailyProgress(int delta, {int wordsDelta = 1, int xpDelta = 10}) async {
    final nextPct = (state.dailyProgressPercent + delta).clamp(0, 100);
    final nextWords = state.wordsPracticed + wordsDelta;
    final nextXp = state.xpTotal + xpDelta;
    state = state.copyWith(
      dailyProgressPercent: nextPct,
      wordsPracticed: nextWords,
      xpTotal: nextXp,
    );
    await _box.put('daily_progress', nextPct);
    await _box.put('words_practiced', nextWords);
    await _box.put('xp_total', nextXp);
  }

  Future<void> toggleVideoWatched(String videoId, {int xpReward = 30}) async {
    final list = List<String>.from(state.watchedVideoIds);
    var nextXp = state.xpTotal;
    var nextPct = state.dailyProgressPercent;
    if (list.contains(videoId)) {
      list.remove(videoId);
      nextXp = (nextXp - xpReward).clamp(0, 999999);
    } else {
      list.add(videoId);
      nextXp += xpReward;
      nextPct = (nextPct + 10).clamp(0, 100);
    }
    state = state.copyWith(
      watchedVideoIds: list,
      xpTotal: nextXp,
      dailyProgressPercent: nextPct,
    );
    await _box.put('watched_videos', list);
    await _box.put('xp_total', nextXp);
    await _box.put('daily_progress', nextPct);
  }

  Future<void> recordQuizCompletion({
    required String lessonId,
    required int score,
    required int total,
  }) async {
    final completed = List<String>.from(state.completedLessonIds);
    if (score >= (total / 2).ceil() && !completed.contains(lessonId)) {
      completed.add(lessonId);
    }
    final nextQuizzes = state.quizzesPassed + 1;
    final nextPct = (state.dailyProgressPercent + 20).clamp(0, 100);
    final nextXp = state.xpTotal + (score * 15);
    state = state.copyWith(
      dailyProgressPercent: nextPct,
      completedLessonIds: completed,
      quizzesPassed: nextQuizzes,
      xpTotal: nextXp,
    );
    await _box.put('daily_progress', nextPct);
    await _box.put('completed_lessons', completed);
    await _box.put('quizzes_passed', nextQuizzes);
    await _box.put('xp_total', nextXp);
  }

  Future<void> completePhonicsLevel(
    int levelNumber, {
    int xpReward = 30,
  }) async {
    final completed = List<int>.from(state.completedLevels);
    final newlyCompleted = !completed.contains(levelNumber);
    if (newlyCompleted) {
      completed.add(levelNumber);
      completed.sort();
    }
    final nextUnlocked = (levelNumber + 1) > state.unlockedLevel
        ? (levelNumber + 1).clamp(1, 10)
        : state.unlockedLevel;
    final nextXp = newlyCompleted ? state.xpTotal + xpReward : state.xpTotal;
    final nextPct = newlyCompleted
        ? (state.dailyProgressPercent + 15).clamp(0, 100)
        : state.dailyProgressPercent;

    state = state.copyWith(
      completedLevels: completed,
      unlockedLevel: nextUnlocked,
      xpTotal: nextXp,
      dailyProgressPercent: nextPct,
    );

    await _box.put('completed_levels', completed);
    await _box.put('unlocked_level', nextUnlocked);
    await _box.put('xp_total', nextXp);
    await _box.put('daily_progress', nextPct);
  }
}

final progressProvider =
    StateNotifierProvider<ProgressController, ProgressState>((ref) {
  return ProgressController(ref.read(settingsBoxProvider));
});

/// Reactive stats for Hive audio storage.
final audioCacheStatsProvider = StateProvider<AudioCacheStats>((ref) {
  return ref.read(hiveAudioServiceProvider).getStats();
});

/// Navigation flag stored in Hive for first launch language selection.
final onboardingCompleteProvider = StateProvider<bool>((ref) {
  return (ref.read(settingsBoxProvider).get('first_launch_done') as bool?) ??
      false;
});

final updateServiceProvider = Provider<UpdateService>((ref) => UpdateService());

class AutoCheckUpdatesController extends StateNotifier<bool> {
  AutoCheckUpdatesController(this._box)
      : super((_box.get('auto_check_updates') as bool?) ?? true);

  final Box<dynamic> _box;

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    await _box.put('auto_check_updates', enabled);
  }
}

final autoCheckUpdatesProvider =
    StateNotifierProvider<AutoCheckUpdatesController, bool>((ref) {
  return AutoCheckUpdatesController(ref.read(settingsBoxProvider));
});

final currentAppVersionProvider = FutureProvider<String>((ref) {
  return ref.read(updateServiceProvider).getCurrentVersion();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService(
    notificationsBox: HiveBoxes.notifications,
    settingsBox: ref.read(settingsBoxProvider),
  );
});

class NotificationsState {
  const NotificationsState({
    required this.items,
    required this.readIds,
    this.loading = false,
  });

  final List<AppNotification> items;
  final Set<String> readIds;
  final bool loading;

  int get unreadCount =>
      items.where((item) => !readIds.contains(item.id)).length;

  NotificationsState copyWith({
    List<AppNotification>? items,
    Set<String>? readIds,
    bool? loading,
  }) {
    return NotificationsState(
      items: items ?? this.items,
      readIds: readIds ?? this.readIds,
      loading: loading ?? this.loading,
    );
  }
}

class NotificationsController extends StateNotifier<NotificationsState> {
  NotificationsController(this._service, this._isOnline)
      : super(
          NotificationsState(
            items: _service.getCachedNotifications(),
            readIds: _service.getReadIds(),
          ),
        );

  final NotificationService _service;
  final bool Function() _isOnline;

  Future<bool> refresh() async {
    state = state.copyWith(loading: true);
    final ok = await _service.refreshFromGitHub(isOnline: _isOnline());
    state = state.copyWith(
      items: _service.getCachedNotifications(),
      readIds: _service.getReadIds(),
      loading: false,
    );
    return ok;
  }

  Future<void> markAsRead(String id) async {
    final updated = Set<String>.from(state.readIds)..add(id);
    state = state.copyWith(readIds: updated);
    await _service.markAsRead(id);
  }

  Future<void> markAllAsRead() async {
    final updated = Set<String>.from(state.readIds)
      ..addAll(state.items.map((e) => e.id));
    state = state.copyWith(readIds: updated);
    await _service.markAllAsRead();
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsController, NotificationsState>((ref) {
  return NotificationsController(
    ref.read(notificationServiceProvider),
    () => ref.read(isOnlineProvider),
  );
});

class VideoNotesController extends StateNotifier<List<VideoWordNote>> {
  VideoNotesController(this._box) : super(_load(_box));

  final Box<dynamic> _box;

  static List<VideoWordNote> _load(Box<dynamic> box) {
    final list = box.values
        .whereType<Map>()
        .map((m) => VideoWordNote.fromMap(m))
        .where((n) => n.id.isNotEmpty)
        .toList();
    list.sort((a, b) => b.createdAtIso.compareTo(a.createdAtIso));
    return list;
  }

  Future<void> addNote({
    required String videoId,
    required String videoTitle,
    required String wordEn,
    required String meaningAr,
  }) async {
    final note = VideoWordNote(
      id: 'vnote_${DateTime.now().microsecondsSinceEpoch}',
      videoId: videoId,
      videoTitle: videoTitle,
      wordEn: wordEn.trim(),
      meaningAr: meaningAr.trim(),
      createdAtIso: DateTime.now().toIso8601String(),
    );
    state = [note, ...state];
    await _box.put(note.id, note.toMap());
  }

  Future<void> updateNote({
    required String id,
    required String wordEn,
    required String meaningAr,
  }) async {
    VideoWordNote? updatedNote;
    state = state.map((n) {
      if (n.id != id) return n;
      updatedNote = VideoWordNote(
        id: n.id,
        videoId: n.videoId,
        videoTitle: n.videoTitle,
        wordEn: wordEn.trim(),
        meaningAr: meaningAr.trim(),
        createdAtIso: n.createdAtIso,
      );
      return updatedNote!;
    }).toList();
    if (updatedNote != null) {
      await _box.put(updatedNote!.id, updatedNote!.toMap());
    }
  }

  Future<void> deleteNote(String id) async {
    state = state.where((n) => n.id != id).toList();
    await _box.delete(id);
  }
}

final videoNotesProvider =
    StateNotifierProvider<VideoNotesController, List<VideoWordNote>>((ref) {
  return VideoNotesController(HiveBoxes.videoNotes);
});
