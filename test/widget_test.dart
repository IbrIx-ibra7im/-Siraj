import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:my_app/app.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/core/utils/wav_synthesizer.dart';
import 'package:my_app/data/local/hive_audio_service.dart';
import 'package:my_app/data/local/hive_boxes.dart';
import 'package:my_app/data/models/app_release_info.dart';
import 'package:my_app/data/models/speaker_voice.dart';
import 'package:my_app/data/models/vocab_model.dart';
import 'package:my_app/data/repositories/dictionary_repository.dart';
import 'package:my_app/data/repositories/lesson_repository.dart';
import 'package:my_app/data/repositories/phonics_repository.dart';
import 'package:my_app/data/repositories/profile_repository.dart';
import 'package:my_app/data/services/notification_service.dart';
import 'package:my_app/data/services/update_service.dart';
import 'package:my_app/l10n/app_localizations.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/screens/lesson_alphabet_screen.dart';
import 'package:my_app/presentation/screens/notifications_screen.dart';
import 'package:my_app/presentation/screens/phonics_blending_screen.dart';
import 'package:my_app/presentation/screens/phonics_consonants_screen.dart';
import 'package:my_app/presentation/screens/phonics_letter_sounds_screen.dart';
import 'package:my_app/presentation/screens/phonics_levels_screen.dart';
import 'package:my_app/presentation/screens/phonics_quiz_screen.dart';
import 'package:my_app/presentation/screens/phonics_vowels_screen.dart';
import 'package:my_app/presentation/screens/pronunciation_studio_screen.dart';
import 'package:my_app/presentation/screens/settings_screen.dart';
import 'package:my_app/presentation/screens/video_lessons_screen.dart';
import 'package:my_app/presentation/screens/word_building_screen.dart';
import 'package:my_app/presentation/widgets/in_app_youtube_player.dart';
import 'package:my_app/presentation/widgets/silent_word.dart';
import 'package:my_app/presentation/widgets/update_dialog.dart';
import 'package:my_app/presentation/widgets/vocab_row.dart';

class _FakeTtsEngine implements TtsEngine {
  final List<String> spoken = [];
  String? lastLocale;
  SpeakerVoice? lastVoice;
  bool lastSlow = false;
  final List<bool> slowFlags = [];
  bool available = true;

  @override
  Future<bool> isLanguageAvailable(String locale) async => available;

  @override
  Future<void> setLanguage(String locale) async {
    lastLocale = locale;
  }

  @override
  Future<void> configureVoice({
    required String locale,
    required SpeakerVoice voice,
    bool slow = false,
  }) async {
    lastVoice = voice;
    lastSlow = slow;
    slowFlags.add(slow);
  }

  @override
  Future<void> speak(String text) async {
    spoken.add(text);
  }

  @override
  Future<void> stop() async {}
}

class _FakeBinaryPlayer implements BinaryAudioPlayer {
  final List<Uint8List> playedBytes = [];

  @override
  Future<void> playBytes(Uint8List bytes) async {
    playedBytes.add(bytes);
  }

  @override
  Future<void> stop() async {}
}

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('unimate_hive_test_');
    Hive.init(tempDir.path);
    await HiveBoxes.initHiveAndSeed(useTempPath: true);
  });

  tearDown(() async {
    await Future.any<void>([
      Hive.close(),
      Future<void>.delayed(const Duration(seconds: 2)),
    ]);
    if (tempDir.existsSync()) {
      try {
        tempDir.deleteSync(recursive: true);
      } catch (_) {}
    }
  });

  test('Unicode ltr isolate helper & lookup normalization', () {
    expect(ltr('apple'), '\u2066apple\u2069');
    expect(normalizeLookupWord('  Apple! '), 'apple');
    expect(normalizeLookupWord('"knife,"'), 'knife');
  });

  test('WavSynthesizer produces valid RIFF/WAVE binary audio', () {
    final wav = WavSynthesizer.synthesizeWordAudio('apple', accent: 'us');
    expect(wav.length, greaterThan(44));
    expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
    expect(String.fromCharCodes(wav.sublist(8, 12)), 'WAVE');
  });

  test('HiveAudioService saves audio files in Hive and plays offline', () async {
    final fakeTts = _FakeTtsEngine()..available = false;
    final fakePlayer = _FakeBinaryPlayer();
    final audioSvc = HiveAudioService(
      audioFilesBox: HiveBoxes.audioFiles,
      audioMetaBox: HiveBoxes.audioMeta,
      ttsEngine: fakeTts,
      binaryPlayer: fakePlayer,
    );

    final preloaded = await audioSvc.preloadAllOfflineAudio(isOnline: false);
    expect(preloaded, greaterThan(50));

    final stats = audioSvc.getStats();
    expect(stats.fileCount, greaterThan(50));
    expect(stats.totalBytes, greaterThan(10000));
    expect(
      audioSvc.hasCachedAudio(lang: 'en', accent: 'us', text: 'apple'),
      isTrue,
    );
    expect(
      audioSvc.hasCachedAudio(lang: 'en', accent: 'uk', text: 'apple'),
      isTrue,
    );

    // Play offline when TTS is unavailable -> uses Hive-stored WAV bytes
    final result = await audioSvc.speakEnglish(
      'apple',
      british: true,
      isOnline: false,
    );
    expect(result.cachedInHive, isTrue);
    expect(result.origin, AudioPlaybackOrigin.hiveOfflineWavOnly);
    expect(fakePlayer.playedBytes, isNotEmpty);

    // Play with TTS available -> sets en-US / en-GB correctly
    fakeTts.available = true;
    await audioSvc.speakEnglish('apple', british: false, isOnline: false);
    expect(fakeTts.lastLocale, 'en-US');
    await audioSvc.speakEnglish('apple', british: true, isOnline: false);
    expect(fakeTts.lastLocale, 'en-GB');
  });

  test('DictionaryRepository works offline via Hive cache', () async {
    final repo = DictionaryRepository(vocabularyBox: HiveBoxes.vocabulary);

    final found = await repo.lookupWord('Apple!', isOnline: false);
    expect(found.source, LookupSource.hiveCache);
    expect(found.vocab?.translationAr, 'تفاحة');

    final missing = await repo.lookupWord('xyzunknown', isOnline: false);
    expect(missing.source, LookupSource.notFound);
    expect(missing.vocab, isNull);
  });

  test('LocaleController persists language in Hive across restarts', () async {
    final container = ProviderContainer(
      overrides: [
        isOnlineProvider.overrideWith(
          (ref) => ConnectivityController(
            ref.read(settingsBoxProvider),
            listenPlatform: false,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(localeProvider.notifier).setLocale('ar');
    expect(container.read(localeProvider).languageCode, 'ar');
    expect(HiveBoxes.settings.get('locale'), 'ar');

    await container.read(localeProvider.notifier).setLocale('en');
    expect(container.read(localeProvider).languageCode, 'en');
    expect(HiveBoxes.settings.get('locale'), 'en');
  });

  testWidgets('SilentWord renders strikethrough on silent indices',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SilentWord(word: 'knife', silent: {0}),
        ),
      ),
    );

    final richText = tester.widget<RichText>(find.byType(RichText));
    final rootSpan = richText.text as TextSpan;
    final letterSpans =
        (rootSpan.children!.first as TextSpan).children!.cast<TextSpan>();
    expect(letterSpans.length, 5);
    expect(letterSpans[0].style?.decoration, TextDecoration.lineThrough);
    expect(letterSpans[0].style?.color, Colors.grey);
    expect(letterSpans[1].style, isNull);
  });

  testWidgets('VocabRow respects pronunciation & translation visibility',
      (tester) async {
    var spoke = false;
    const item = Vocab(
      id: 'v1',
      lessonId: 'l2',
      wordEn: 'apple',
      translationAr: 'تفاحة',
      pronunciationAr: 'آبل',
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: VocabRow(
            item: item,
            showPronunciation: true,
            showTranslation: false,
            onSpeak: () => spoke = true,
          ),
        ),
      ),
    );

    expect(find.text('apple'), findsOneWidget);
    expect(find.text('آبل'), findsOneWidget);
    expect(find.text('تفاحة'), findsNothing);

    await tester.tap(find.byIcon(Icons.volume_up));
    expect(spoke, isTrue);
  });

  test('UpdateService SemVer comparison and GitHub release parsing', () async {
    expect(AppReleaseInfo.cleanVersion(' v1.1.0 '), '1.1.0');
    expect(UpdateService.isNewerVersion('v1.1.0', '1.0.0'), isTrue);
    expect(UpdateService.isNewerVersion('1.10.0', '1.2.0'), isTrue);
    expect(UpdateService.isNewerVersion('v1.0.0', '1.0.0+1'), isFalse);
    expect(UpdateService.isNewerVersion('1.0.1', '1.0.0+5'), isTrue);

    final mockJson = {
      'tag_name': 'v1.1.0',
      'name': 'تحديث سراج 1.1.0',
      'body': '- إضافة دروس جديدة\n- تحسين الصوت',
      'html_url': 'https://github.com/IbrIx-ibra7im/-Siraj/releases/tag/v1.1.0',
      'published_at': '2026-12-07T04:00:00Z',
      'assets': [
        {
          'name': 'Siraj-release.apk',
          'browser_download_url':
              'https://github.com/IbrIx-ibra7im/-Siraj/releases/download/v1.1.0/Siraj-release.apk',
        },
      ],
    };

    final info = AppReleaseInfo.fromGitHubJson(
      mockJson,
      platformOverride: TargetPlatform.android,
    );
    expect(info.version, '1.1.0');
    expect(info.downloadUrl.endsWith('Siraj-release.apk'), isTrue);

    final fallbackInfo = AppReleaseInfo.fromGitHubJson({
      ...mockJson,
      'assets': <dynamic>[],
    });
    expect(fallbackInfo.downloadUrl, fallbackInfo.htmlUrl);

    final client = MockClient((req) async {
      return http.Response.bytes(
        utf8.encode(jsonEncode(mockJson)),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final svc = UpdateService(
      httpClient: client,
      currentVersionLoader: () async => '1.0.0+1',
    );
    expect(await svc.getCurrentVersion(), '1.0.0');
    final res = await svc.checkForUpdate(isOnline: true);
    expect(res.status, UpdateStatus.updateAvailable);
    expect(res.releaseInfo?.version, '1.1.0');

    final offlineRes = await svc.checkForUpdate(isOnline: false);
    expect(offlineRes.status, UpdateStatus.error);
  });

  testWidgets('UpdateDialog renders Arabic RTL details and handles buttons',
      (tester) async {
    Uri? launchedUri;
    const release = AppReleaseInfo(
      tagName: 'v1.1.0',
      version: '1.1.0',
      name: 'تحديث سراج الجديد',
      body: 'إضافة نظام الفحص التلقائي للتحديثات.',
      htmlUrl: 'https://github.com/IbrIx-ibra7im/-Siraj/releases/tag/v1.1.0',
      downloadUrl:
          'https://github.com/IbrIx-ibra7im/-Siraj/releases/download/v1.1.0/Siraj-release.apk',
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: UpdateDialog(
            currentVersion: '1.0.0',
            release: release,
            onLaunchUrl: (uri) async {
              launchedUri = uri;
              return true;
            },
          ),
        ),
      ),
    );

    expect(find.text('إصدار جديد متوفر!'), findsOneWidget);
    expect(find.text('ما الجديد في هذا الإصدار:'), findsOneWidget);
    expect(find.text('إضافة نظام الفحص التلقائي للتحديثات.'), findsOneWidget);

    expect(find.text('تحديث الآن'), findsOneWidget);
    await tester.tap(find.text('تحديث الآن'));
    expect(launchedUri.toString(), release.downloadUrl);

    await tester.tap(find.text('صفحة الإصدار'));
    expect(launchedUri.toString(), release.htmlUrl);
  });

  test('All 51 YouTube video clips & 6 lessons are seeded offline in Hive',
      () async {
    final repo = LessonRepository(
      lessonsBox: HiveBoxes.lessons,
      vocabularyBox: HiveBoxes.vocabulary,
      alphabetBox: HiveBoxes.alphabet,
      silentRulesBox: HiveBoxes.silentRules,
      questionsBox: HiveBoxes.questions,
      videosBox: HiveBoxes.videos,
    );

    final lessons = repo.getLessons();
    expect(lessons.length, 6);

    final videos = repo.getVideos();
    expect(videos.length, 51);
    expect(videos.first.videoId, 'qFS4nQG39L4');
    expect(videos.last.videoId, '-kM8eJFPdtU');

    final progress = ProgressController(HiveBoxes.settings);
    final startXp = progress.state.xpTotal;
    await progress.toggleVideoWatched(videos.first.videoId);
    expect(progress.state.watchedVideoIds, contains(videos.first.videoId));
    expect(progress.state.xpTotal, startXp + 30);
  });

  testWidgets('VideoLessonsScreen renders Arabic title and searches 51 clips',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isOnlineProvider.overrideWith(
            (ref) => ConnectivityController(
              ref.read(settingsBoxProvider),
              listenPlatform: false,
            ),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const VideoLessonsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('التعلم من مقاطع الفيديو'), findsOneWidget);
    expect(find.textContaining('50'), findsNothing);
    await tester.enterText(find.byType(TextField), 'ملكة الثلج 50');
    await tester.pumpAndSettle();
    expect(
      find.text('تعلم الانجليزية بطريقة التلقين السمعي من فيلم ملكة الثلج 50'),
      findsOneWidget,
    );

    // Tap video card to open in-app player detail screen
    await tester.tap(
      find.text('تعلم الانجليزية بطريقة التلقين السمعي من فيلم ملكة الثلج 50'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(InAppYouTubePlayer), findsOneWidget);
    expect(find.text('تشغيل الفيديو داخل التطبيق'), findsOneWidget);

    // Scroll down to Video Study Reference Notes card and save a word
    await tester.drag(find.byType(ListView), const Offset(0, -450));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'courage');
    await tester.enterText(find.byType(TextField).at(1), 'الشجاعة');
    await tester.ensureVisible(find.text('حفظ في مرجع المذاكرة'));
    await tester.tap(find.text('حفظ في مرجع المذاكرة'));
    await tester.pumpAndSettle();

    expect(find.text('courage'), findsOneWidget);
    expect(find.text('الشجاعة'), findsOneWidget);
    expect(HiveBoxes.videoNotes.length, 1);
  });

  testWidgets('PronunciationStudioScreen pronounces typed word & shows meaning',
      (tester) async {
    final fakeTts = _FakeTtsEngine();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isOnlineProvider.overrideWith(
            (ref) => ConnectivityController(
              ref.read(settingsBoxProvider),
              listenPlatform: false,
            ),
          ),
          hiveAudioServiceProvider.overrideWithValue(
            HiveAudioService(
              audioFilesBox: HiveBoxes.audioFiles,
              audioMetaBox: HiveBoxes.audioMeta,
              ttsEngine: fakeTts,
              binaryPlayer: _FakeBinaryPlayer(),
            ),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const PronunciationStudioScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'apple');
    await tester.tap(find.text('انطق الكلمة'));
    await tester.pumpAndSettle();

    expect(fakeTts.spoken, contains('apple'));
    expect(find.text('تفاحة'), findsOneWidget);

    // Switch speaker voice from Female to Male ("ولد") and verify configureVoice
    await tester.ensureVisible(find.text('ولد'));
    await tester.tap(find.text('ولد'));
    await tester.pumpAndSettle();
    expect(fakeTts.lastVoice?.gender, SpeakerGender.male);
    expect(HiveBoxes.settings.get('speaker_voice_id'), SpeakerVoice.maleDeep.id);
  });

  test('NotificationService fetches GitHub JSON, caches in Hive & tracks read',
      () async {
    final mockList = [
      {
        'id': 'notif-gh-1',
        'type': 'lesson',
        'title_ar': 'درس جديد من GitHub',
        'title_en': 'New Lesson from GitHub',
        'body_ar': 'تم نشر درس جديد الآن.',
        'body_en': 'A new lesson is now live.',
        'date': '2026-12-08',
        'action_url': '',
      }
    ];
    final svc = NotificationService(
      notificationsBox: HiveBoxes.notifications,
      settingsBox: HiveBoxes.settings,
      httpClient: MockClient(
        (_) async => http.Response.bytes(
          utf8.encode(jsonEncode(mockList)),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      ),
    );

    final ok = await svc.refreshFromGitHub(isOnline: true);
    expect(ok, isTrue);

    final items = svc.getCachedNotifications();
    expect(items.length, 1);
    expect(items.first.titleFor('ar'), 'درس جديد من GitHub');

    await svc.markAsRead('notif-gh-1');
    expect(svc.getReadIds(), contains('notif-gh-1'));
  });

  testWidgets('NotificationsScreen renders cached notifications and marks read',
      (tester) async {
    final svc = NotificationService(
      notificationsBox: HiveBoxes.notifications,
      settingsBox: HiveBoxes.settings,
      httpClient: MockClient(
        (_) async => http.Response('[]', 200),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isOnlineProvider.overrideWith(
            (ref) => ConnectivityController(
              ref.read(settingsBoxProvider),
              listenPlatform: false,
            ),
          ),
          notificationServiceProvider.overrideWithValue(svc),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const NotificationsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('الإشعارات'), findsOneWidget);
    expect(find.text('أهلاً بك في سراج'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.done_all));
    await tester.pumpAndSettle();
    expect(svc.getReadIds(), contains('notif-welcome-v110'));
  });

  testWidgets('App onboarding, guest entry, and instant RTL/LTR switch',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isOnlineProvider.overrideWith(
            (ref) => ConnectivityController(
              ref.read(settingsBoxProvider),
              listenPlatform: false,
            ),
          ),
          hiveAudioServiceProvider.overrideWithValue(
            HiveAudioService(
              audioFilesBox: HiveBoxes.audioFiles,
              audioMetaBox: HiveBoxes.audioMeta,
              ttsEngine: _FakeTtsEngine(),
              binaryPlayer: _FakeBinaryPlayer(),
            ),
          ),
          updateServiceProvider.overrideWithValue(
            UpdateService(
              httpClient: MockClient(
                (_) async => http.Response('{"tag_name":"v1.0.0"}', 200),
              ),
              currentVersionLoader: () async => '1.0.0',
            ),
          ),
          notificationServiceProvider.overrideWithValue(
            NotificationService(
              notificationsBox: HiveBoxes.notifications,
              settingsBox: HiveBoxes.settings,
              httpClient: MockClient(
                (_) async => http.Response('[]', 500),
              ),
            ),
          ),
        ],
        child: const UniMateApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Select Arabic (RTL) and tap Continue
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('سراج | Siraj'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('سراج | Siraj'))),
      TextDirection.rtl,
    );

    await tester.ensureVisible(find.textContaining('متابعة'));
    await tester.tap(find.textContaining('متابعة'));
    await tester.pumpAndSettle();

    // Enters main shell directly without requiring sign-in
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);

    // Switch to Settings and toggle to English (LTR)
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();

    // Directionality switched immediately to LTR and English labels appear
    expect(find.text('Settings'), findsWidgets);
    expect(
      Directionality.of(tester.element(find.text('Settings').first)),
      TextDirection.ltr,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  test('Stage 1 Phonics models, repository, slow audio, and 10-level progress',
      () async {
    final lessonRepo = LessonRepository(
      lessonsBox: HiveBoxes.lessons,
      vocabularyBox: HiveBoxes.vocabulary,
      alphabetBox: HiveBoxes.alphabet,
      silentRulesBox: HiveBoxes.silentRules,
      questionsBox: HiveBoxes.questions,
      videosBox: HiveBoxes.videos,
    );
    final letters = lessonRepo.getAlphabetLetters();
    expect(letters.length, 26);
    expect(letters.first.upper, 'A');
    expect(letters.first.exampleWord, 'Apple');
    expect(letters.first.letterSound, isNotEmpty);
    expect(letters.first.soundApproxAr, isNotEmpty);

    final phonicsRepo = PhonicsRepository(phonicsBox: HiveBoxes.phonics);
    expect(phonicsRepo.getLevels().length, 10);
    expect(phonicsRepo.getVowels().length, 5);
    expect(phonicsRepo.getConsonants().length, 21);
    expect(phonicsRepo.getSyllables().length, 60);
    expect(phonicsRepo.findSyllable('B', 'A')?.syllable, 'BA');
    expect(phonicsRepo.getWordBuildingItems().length, 14);
    expect(phonicsRepo.getSentences().length, 4);

    final fakeTts = _FakeTtsEngine();
    final audioSvc = HiveAudioService(
      audioFilesBox: HiveBoxes.audioFiles,
      audioMetaBox: HiveBoxes.audioMeta,
      ttsEngine: fakeTts,
      binaryPlayer: _FakeBinaryPlayer(),
    );
    final profileRepo = ProfileRepository(
      settingsBox: HiveBoxes.settings,
      accountsBox: HiveBoxes.accounts,
      syncQueueBox: HiveBoxes.syncQueue,
    );
    final settingsCtrl = LearningSettingsController(
      HiveBoxes.settings,
      profileRepo,
      () => false,
      (v) => audioSvc.activeVoice = v,
      (slow) => audioSvc.slowSpeed = slow,
    );
    await settingsCtrl.setSlowAudioMode(true);
    expect(audioSvc.slowSpeed, isTrue);

    await audioSvc.speakWordBlendingSequence(
      partSounds: ['kuh', 'a', 'tuh'],
      fullWord: 'cat',
      british: false,
      isOnline: false,
    );
    expect(fakeTts.slowFlags, [true, true, true, true]);
    expect(fakeTts.spoken, containsAllInOrder(['kuh', 'a', 'tuh', 'cat']));

    final progressCtrl = ProgressController(HiveBoxes.settings);
    expect(progressCtrl.state.unlockedLevel, 1);
    await progressCtrl.completePhonicsLevel(1);
    expect(progressCtrl.state.unlockedLevel, 2);
    expect(progressCtrl.state.isLevelCompleted(1), isTrue);
    expect(progressCtrl.state.isLevelUnlocked(2), isTrue);
    expect(progressCtrl.state.isLevelUnlocked(3), isFalse);
  });

  testWidgets('Stage 2 Phonics Alphabet, Vowels, Consonants & Blending screens',
      (tester) async {
    final fakeTts = _FakeTtsEngine();
    final audioSvc = HiveAudioService(
      audioFilesBox: HiveBoxes.audioFiles,
      audioMetaBox: HiveBoxes.audioMeta,
      ttsEngine: fakeTts,
      binaryPlayer: _FakeBinaryPlayer(),
    );

    Widget wrapWithApp(Widget screen) {
      return ProviderScope(
        overrides: [
          isOnlineProvider.overrideWith(
            (ref) => ConnectivityController(
              ref.read(settingsBoxProvider),
              listenPlatform: false,
            ),
          ),
          hiveAudioServiceProvider.overrideWithValue(audioSvc),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: screen,
        ),
      );
    }

    // 1. Alphabet Phonics spotlight & B letter selection
    await tester.pumpWidget(
      wrapWithApp(
        const LessonAlphabetScreen(phonicsLevelNumber: 1, initialTab: 1),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Apple'), findsWidgets);
    await tester.tap(find.text('Bb').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Ball'), findsWidgets);
    expect(fakeTts.spoken, isNotEmpty);

    // 2. Vowels screen & Short/Long toggle + Harakat visual guide card
    await tester.pumpWidget(wrapWithApp(const PhonicsVowelsScreen()));
    await tester.pumpAndSettle();
    expect(
      find.text('لماذا نشبّه الحروف المتحركة بحركات اللغة العربية؟'),
      findsOneWidget,
    );
    expect(find.text('ba'), findsOneWidget);
    expect(find.text('fu'), findsOneWidget);
    await tester.tap(find.text('fu'));
    await tester.pumpAndSettle();
    expect(fakeTts.spoken, contains('fuh'));
    await tester.scrollUntilVisible(
      find.text('E'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('E').first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('/e/'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('/e/'), findsOneWidget);

    // 3. Consonants screen & vowel linking
    await tester.pumpWidget(wrapWithApp(const PhonicsConsonantsScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('/b/'), findsWidgets);
    await tester.tap(find.text('BO').first);
    await tester.pumpAndSettle();
    expect(find.text('B + O = BO'), findsOneWidget);

    // 4. Phonics Blending matrix (BA default + MU tap)
    await tester.pumpWidget(wrapWithApp(const PhonicsBlendingScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(RichText), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('MU', findRichText: true),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(ListView), const Offset(0, -120));
    await tester.pumpAndSettle();
    await tester.tap(find.text('MU', findRichText: true).first);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, 700));
    await tester.pumpAndSettle();
    expect(find.textContaining('mud'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets(
      'Stage 3 WordBuilding, PhonicsLevels gating & 8-type PhonicsQuiz',
      (tester) async {
    final fakeTts = _FakeTtsEngine();
    final audioSvc = HiveAudioService(
      audioFilesBox: HiveBoxes.audioFiles,
      audioMetaBox: HiveBoxes.audioMeta,
      ttsEngine: fakeTts,
      binaryPlayer: _FakeBinaryPlayer(),
    );

    Widget wrapWithApp(Widget screen) {
      return ProviderScope(
        overrides: [
          isOnlineProvider.overrideWith(
            (ref) => ConnectivityController(
              ref.read(settingsBoxProvider),
              listenPlatform: false,
            ),
          ),
          hiveAudioServiceProvider.overrideWithValue(audioSvc),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: screen,
        ),
      );
    }

    // 1. Word Building screen: build C-A-T interactively
    await tester.pumpWidget(wrapWithApp(const WordBuildingScreen()));
    await tester.pumpAndSettle();
    expect(find.textContaining('قطة'), findsWidgets);
    await tester.drag(find.byType(ListView), const Offset(0, -320));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, 'C'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, 'A'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ActionChip, 'T'));
    await tester.pumpAndSettle();
    expect(find.textContaining('إجابة صحيحة'), findsOneWidget);

    // 2. Phonics Levels Screen: 10 levels rendered & Level 2 gated behind Level 1
    await tester.pumpWidget(wrapWithApp(const PhonicsLevelsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('المستوى 1'), findsOneWidget);
    expect(find.text('المستوى 2'), findsOneWidget);
    await tester.tap(find.text('المستوى 2'));
    await tester.pumpAndSettle();
    expect(find.text('أكمل المستوى السابق لفتح هذا المستوى'), findsOneWidget);

    // 3. Phonics Quiz Screen: answer first question & advance
    await tester.pumpWidget(wrapWithApp(const PhonicsQuizScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('/æ/').first);
    await tester.pumpAndSettle();
    expect(find.text('إجابة صحيحة!'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -160));
    await tester.pumpAndSettle();
    await tester.tap(find.text('السؤال التالي'));
    await tester.pumpAndSettle();
    expect(find.text('🔊'), findsOneWidget);
    expect(find.textContaining('M'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  test('Video notes & dictionary repository add, edit, and delete in Hive',
      () async {
    // 1. VideoNotesController add -> edit -> delete
    final notesCtrl = VideoNotesController(HiveBoxes.videoNotes);
    await notesCtrl.addNote(
      videoId: 'v1',
      videoTitle: 'Clip 1',
      wordEn: 'snow',
      meaningAr: 'ثلج',
    );
    expect(notesCtrl.state.length, 1);
    final noteId = notesCtrl.state.first.id;
    await notesCtrl.updateNote(
      id: noteId,
      wordEn: 'snowflake',
      meaningAr: 'ندفة ثلج',
    );
    expect(notesCtrl.state.first.wordEn, 'snowflake');
    expect(notesCtrl.state.first.meaningAr, 'ندفة ثلج');
    await notesCtrl.deleteNote(noteId);
    expect(notesCtrl.state, isEmpty);

    // 2. DictionaryRepository add -> edit -> delete custom word
    final dictRepo = DictionaryRepository(vocabularyBox: HiveBoxes.vocabulary);
    final added = await dictRepo.saveCustomWord(
      wordEn: 'glacier',
      translationAr: 'نهر جليدي',
    );
    expect(
      dictRepo.searchLocal('glacier').any((v) => v.id == added.id),
      isTrue,
    );
    await dictRepo.saveCustomWord(
      id: added.id,
      wordEn: 'glacier',
      translationAr: 'جبل جليدي',
    );
    expect(
      dictRepo
          .searchLocal('glacier')
          .firstWhere((v) => v.id == added.id)
          .translationAr,
      'جبل جليدي',
    );
    await dictRepo.deleteWord(added.id);
    expect(
      dictRepo.searchLocal('glacier').any((v) => v.id == added.id),
      isFalse,
    );
  });

  testWidgets('Settings WhatsApp send clears field & shows designer info',
      (tester) async {
    Uri? launchedUri;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isOnlineProvider.overrideWith(
            (ref) => ConnectivityController(
              ref.read(settingsBoxProvider),
              listenPlatform: false,
            ),
          ),
          hiveAudioServiceProvider.overrideWithValue(
            HiveAudioService(
              audioFilesBox: HiveBoxes.audioFiles,
              audioMetaBox: HiveBoxes.audioMeta,
              ttsEngine: _FakeTtsEngine(),
              binaryPlayer: _FakeBinaryPlayer(),
            ),
          ),
          updateServiceProvider.overrideWithValue(
            UpdateService(
              httpClient: MockClient(
                (_) async => http.Response('{"tag_name":"v1.3.0"}', 200),
              ),
              currentVersionLoader: () async => '1.3.0',
            ),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: SettingsScreen(
            onLaunchExternalUrl: (uri) async {
              launchedUri = uri;
              return true;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('إرسال عبر واتساب'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('إبراهيم أسامة إبراهيم'), findsOneWidget);
    expect(find.text('مراسلة Iba عبر واتساب'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'مرحباً إبراهيم');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('إرسال عبر واتساب'));
    await tester.tap(find.text('إرسال عبر واتساب'));
    await tester.pumpAndSettle();

    expect(
      launchedUri.toString(),
      startsWith('https://wa.me/249906840981?text='),
    );
    expect(find.text('مرحباً إبراهيم'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('PhonicsLetterSoundsScreen plays letter sound rather than name',
      (tester) async {
    final fakeTts = _FakeTtsEngine();
    final audioSvc = HiveAudioService(
      audioFilesBox: HiveBoxes.audioFiles,
      audioMetaBox: HiveBoxes.audioMeta,
      ttsEngine: fakeTts,
      binaryPlayer: _FakeBinaryPlayer(),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isOnlineProvider.overrideWith(
            (ref) => ConnectivityController(
              ref.read(settingsBoxProvider),
              listenPlatform: false,
            ),
          ),
          hiveAudioServiceProvider.overrideWithValue(audioSvc),
        ],
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const PhonicsLetterSoundsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('أصوات الحروف (وليس اسم الحرف)'), findsOneWidget);
    expect(find.textContaining('/k/'), findsWidgets);
    expect(find.text('سي'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Hh'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Hh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hh'));
    await tester.pumpAndSettle();

    expect(fakeTts.spoken, contains('huh'));
    expect(fakeTts.spoken, isNot(contains('H')));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
