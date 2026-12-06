import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/app.dart';
import 'package:my_app/core/config/supabase_config.dart';
import 'package:my_app/data/local/hive_audio_service.dart';
import 'package:my_app/data/local/hive_boxes.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize local Hive database and seed offline lessons, vocabulary,
  // alphabet letters, silent letter rules, and quiz questions.
  await HiveBoxes.initHiveAndSeed();

  // Ensure initial offline audio files exist in Hive on first launch.
  if (HiveBoxes.audioFiles.isEmpty) {
    final audioService = HiveAudioService(
      audioFilesBox: HiveBoxes.audioFiles,
      audioMetaBox: HiveBoxes.audioMeta,
    );
    await audioService.preloadAllOfflineAudio(isOnline: false);
  }

  // Initialize Supabase only when configured via --dart-define.
  if (SupabaseConfig.isConfigured) {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.anonKey,
      );
    } catch (_) {
      // Continue cleanly in offline-first mode.
    }
  }

  runApp(const ProviderScope(child: UniMateApp()));
}
