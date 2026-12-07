import 'dart:typed_data';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:my_app/data/local/offline_seed_data.dart';
import 'package:my_app/data/local/phonics_seed_data.dart';
import 'package:my_app/data/local/video_seed_data.dart';
import 'package:my_app/data/models/app_notification.dart';

class HiveBoxes {
  static const String settingsBoxName = 'settings_box';
  static const String lessonsBoxName = 'lessons_box';
  static const String vocabularyBoxName = 'vocabulary_box';
  static const String alphabetBoxName = 'alphabet_box';
  static const String silentRulesBoxName = 'silent_rules_box';
  static const String questionsBoxName = 'questions_box';
  static const String audioFilesBoxName = 'audio_files_box';
  static const String audioMetaBoxName = 'audio_meta_box';
  static const String syncQueueBoxName = 'sync_queue_box';
  static const String accountsBoxName = 'accounts_box';
  static const String videosBoxName = 'videos_box';
  static const String notificationsBoxName = 'notifications_box';
  static const String videoNotesBoxName = 'video_notes_box';
  static const String phonicsBoxName = 'phonics_box';

  static Future<void> initHiveAndSeed({bool useTempPath = false}) async {
    if (!useTempPath) {
      await Hive.initFlutter();
    }

    await Future.wait([
      Hive.openBox<dynamic>(settingsBoxName),
      Hive.openBox<dynamic>(lessonsBoxName),
      Hive.openBox<dynamic>(vocabularyBoxName),
      Hive.openBox<dynamic>(alphabetBoxName),
      Hive.openBox<dynamic>(silentRulesBoxName),
      Hive.openBox<dynamic>(questionsBoxName),
      Hive.openBox<Uint8List>(audioFilesBoxName),
      Hive.openBox<dynamic>(audioMetaBoxName),
      Hive.openBox<dynamic>(syncQueueBoxName),
      Hive.openBox<dynamic>(accountsBoxName),
      Hive.openBox<dynamic>(videosBoxName),
      Hive.openBox<dynamic>(notificationsBoxName),
      Hive.openBox<dynamic>(videoNotesBoxName),
      Hive.openBox<dynamic>(phonicsBoxName),
    ]);

    await seedOfflineDatabaseIfEmpty();
  }

  static Box<dynamic> get settings => Hive.box<dynamic>(settingsBoxName);
  static Box<dynamic> get lessons => Hive.box<dynamic>(lessonsBoxName);
  static Box<dynamic> get vocabulary => Hive.box<dynamic>(vocabularyBoxName);
  static Box<dynamic> get alphabet => Hive.box<dynamic>(alphabetBoxName);
  static Box<dynamic> get silentRules => Hive.box<dynamic>(silentRulesBoxName);
  static Box<dynamic> get questions => Hive.box<dynamic>(questionsBoxName);
  static Box<Uint8List> get audioFiles =>
      Hive.box<Uint8List>(audioFilesBoxName);
  static Box<dynamic> get audioMeta => Hive.box<dynamic>(audioMetaBoxName);
  static Box<dynamic> get syncQueue => Hive.box<dynamic>(syncQueueBoxName);
  static Box<dynamic> get accounts => Hive.box<dynamic>(accountsBoxName);
  static Box<dynamic> get videos => Hive.box<dynamic>(videosBoxName);
  static Box<dynamic> get notifications =>
      Hive.box<dynamic>(notificationsBoxName);
  static Box<dynamic> get videoNotes =>
      Hive.box<dynamic>(videoNotesBoxName);
  static Box<dynamic> get phonics => Hive.box<dynamic>(phonicsBoxName);

  /// Populates all offline educational data and starter audio files into Hive
  /// so the application works out-of-the-box with zero internet connectivity.
  static Future<void> seedOfflineDatabaseIfEmpty() async {
    if (lessons.length < OfflineSeedData.lessons().length) {
      for (final lesson in OfflineSeedData.lessons()) {
        await lessons.put(lesson.id, lesson.toMap());
      }
    }

    final firstAlpha = alphabet.get('1');
    if (alphabet.isEmpty ||
        (firstAlpha is Map && ((firstAlpha['example_word'] as String?) ?? '').isEmpty)) {
      for (final letter in OfflineSeedData.alphabetLetters()) {
        await alphabet.put(letter.position.toString(), letter.toMap());
      }
    }

    if (phonics.isEmpty) {
      await phonics.put(
        'levels',
        PhonicsSeedData.levels().map((e) => e.toMap()).toList(),
      );
      await phonics.put(
        'vowels',
        PhonicsSeedData.vowels().map((e) => e.toMap()).toList(),
      );
      await phonics.put(
        'consonants',
        PhonicsSeedData.consonants().map((e) => e.toMap()).toList(),
      );
      await phonics.put(
        'syllables',
        PhonicsSeedData.syllables().map((e) => e.toMap()).toList(),
      );
      await phonics.put(
        'word_building',
        PhonicsSeedData.wordBuildingItems().map((e) => e.toMap()).toList(),
      );
      await phonics.put(
        'sentences',
        PhonicsSeedData.sentences().map((e) => e.toMap()).toList(),
      );
    }

    if (silentRules.isEmpty) {
      for (final rule in OfflineSeedData.silentLetterRules()) {
        await silentRules.put(rule.id, rule.toMap());
      }
    }

    if (vocabulary.length < OfflineSeedData.vocabularyItems().length) {
      for (final vocab in OfflineSeedData.vocabularyItems()) {
        await vocabulary.put(vocab.id, vocab.toMap());
      }
    }

    if (questions.length < OfflineSeedData.quizQuestions().length) {
      for (final q in OfflineSeedData.quizQuestions()) {
        await questions.put(q.id, q.toMap());
      }
    }

    if (videos.isEmpty) {
      for (final video in VideoSeedData.frozenPlaylistVideos()) {
        await videos.put(video.videoId, video.toMap());
      }
    }

    if (notifications.isEmpty) {
      const defaults = [
        AppNotification(
          id: 'notif-welcome-v110',
          type: 'update',
          titleAr: 'أهلاً بك في سراج',
          titleEn: 'Welcome to Siraj',
          bodyAr: 'يمكنك متابعة الدروس ومقاطع الفيديو والاستماع للنطق دون إنترنت عبر Hive.',
          bodyEn: 'Enjoy lessons, video clips, and pronunciation offline with Hive.',
          date: '2026-12-07',
        ),
      ];
      for (final n in defaults) {
        await notifications.put(n.id, n.toMap());
      }
    }
  }
}
