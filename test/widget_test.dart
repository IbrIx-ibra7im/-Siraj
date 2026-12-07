import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:my_app/app.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/core/utils/wav_synthesizer.dart';
import 'package:my_app/data/local/hive_audio_service.dart';
import 'package:my_app/data/local/hive_boxes.dart';
import 'package:my_app/data/models/vocab_model.dart';
import 'package:my_app/data/repositories/dictionary_repository.dart';
import 'package:my_app/l10n/app_localizations.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/widgets/silent_word.dart';
import 'package:my_app/presentation/widgets/vocab_row.dart';

class _FakeTtsEngine implements TtsEngine {
  final List<String> spoken = [];
  String? lastLocale;
  bool available = true;

  @override
  Future<bool> isLanguageAvailable(String locale) async => available;

  @override
  Future<void> setLanguage(String locale) async {
    lastLocale = locale;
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
}
