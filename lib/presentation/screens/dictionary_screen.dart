import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/vocab_model.dart';
import 'package:my_app/data/repositories/dictionary_repository.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/widgets/vocab_row.dart';

class DictionaryScreen extends ConsumerStatefulWidget {
  const DictionaryScreen({super.key});

  @override
  ConsumerState<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends ConsumerState<DictionaryScreen> {
  final _searchCtrl = TextEditingController();
  WordLookupResult? _lookupResult;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _runLookup(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _lookupResult = null);
      return;
    }
    final dictRepo = ref.read(dictionaryRepositoryProvider);
    final isOnline = ref.read(isOnlineProvider);
    final result = await dictRepo.lookupWord(query, isOnline: isOnline);
    if (mounted) {
      setState(() => _lookupResult = result);
    }
  }

  Future<void> _speak(Vocab item) async {
    final svc = ref.read(hiveAudioServiceProvider);
    final settings = ref.read(learningSettingsProvider);
    final isOnline = ref.read(isOnlineProvider);
    await svc.speakEnglish(
      item.wordEn,
      british: settings.isBritish,
      remoteUrl: settings.isBritish ? item.audioUkUrl : item.audioUsUrl,
      isOnline: isOnline,
    );
    ref.read(audioCacheStatsProvider.notifier).state = svc.getStats();
  }

  @override
  Widget build(BuildContext context) {
    final dictRepo = ref.read(dictionaryRepositoryProvider);
    final settings = ref.watch(learningSettingsProvider);
    final audioSvc = ref.read(hiveAudioServiceProvider);
    final localMatches = dictRepo.searchLocal(_searchCtrl.text);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.dictionaryTitle),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (value) {
                    setState(() {});
                    _runLookup(value);
                  },
                  onSubmitted: _runLookup,
                  decoration: InputDecoration(
                    hintText: context.l10n.searchWordHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: context.l10n.clearSearch,
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _lookupResult = null);
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.offline_pin, size: 16, color: Colors.teal),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        context.l10n.offlineDictionaryReady,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (_lookupResult != null)
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
              child: Card(
                color: Colors.indigo.shade50,
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.lookupPipelineTitle,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.l10n.lookupStepNormalized(
                          ltr(_lookupResult!.normalizedWord),
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        switch (_lookupResult!.source) {
                          LookupSource.hiveCache => context.l10n.lookupStepHive,
                          LookupSource.supabaseSyncedToHive =>
                            context.l10n.lookupStepSupabase,
                          LookupSource.notFound =>
                            '${context.l10n.lookupStepNotFound} — ${context.l10n.noTranslationFound}',
                        },
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          Expanded(
            child: localMatches.isEmpty
                ? Center(
                    child: Text(context.l10n.noTranslationFound),
                  )
                : ListView.builder(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: localMatches.length,
                    itemBuilder: (context, index) {
                      final item = localMatches[index];
                      return VocabRow(
                        item: item,
                        showPronunciation: true,
                        showTranslation: true,
                        isAudioCached: audioSvc.hasCachedAudio(
                          lang: 'en',
                          accent: settings.accent,
                          text: item.wordEn,
                        ),
                        onSpeak: () => _speak(item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
