import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/video_lesson_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/widgets/vocab_row.dart';
import 'package:url_launcher/url_launcher.dart';

class VideoLessonsScreen extends ConsumerStatefulWidget {
  const VideoLessonsScreen({super.key});

  @override
  ConsumerState<VideoLessonsScreen> createState() => _VideoLessonsScreenState();
}

class _VideoLessonsScreenState extends ConsumerState<VideoLessonsScreen> {
  final _searchCtrl = TextEditingController();
  String _filter = 'all'; // 'all' | 'unwatched' | 'watched'
  bool _refreshing = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refreshPlaylist() async {
    setState(() => _refreshing = true);
    final isOnline = ref.read(isOnlineProvider);
    await ref
        .read(lessonRepositoryProvider)
        .refreshPlaylistFromYouTube(isOnline: isOnline);
    if (!mounted) return;
    setState(() => _refreshing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.playlistRefreshed)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider).languageCode;
    final progress = ref.watch(progressProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final allVideos = ref.read(lessonRepositoryProvider).getVideos();
    final watchedSet = progress.watchedVideoIds.toSet();

    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = allVideos.where((v) {
      final isWatched = watchedSet.contains(v.videoId);
      if (_filter == 'watched' && !isWatched) return false;
      if (_filter == 'unwatched' && isWatched) return false;
      if (query.isNotEmpty) {
        return v.title.toLowerCase().contains(query) ||
            v.index.toString().contains(query);
      }
      return true;
    }).toList();

    final watchedCount =
        allVideos.where((v) => watchedSet.contains(v.videoId)).length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(context.l10n.videoClipsTitle),
        actions: [
          if (isOnline)
            IconButton(
              icon: _refreshing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.refresh),
              tooltip: context.l10n.refreshPlaylistBtn,
              onPressed: _refreshing ? null : _refreshPlaylist,
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.videoPlaylistSubtitle,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryIndigo,
                                  ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          context.l10n.videoWatchedProgress(
                            formatNumber(watchedCount, locale),
                            formatNumber(allVideos.length, locale),
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: allVideos.isEmpty
                                ? 0
                                : watchedCount / allVideos.length,
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: context.l10n.searchVideosHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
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
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(context.l10n.filterAll),
                      selected: _filter == 'all',
                      onSelected: (_) => setState(() => _filter = 'all'),
                    ),
                    ChoiceChip(
                      label: Text(context.l10n.filterUnwatched),
                      selected: _filter == 'unwatched',
                      onSelected: (_) => setState(() => _filter = 'unwatched'),
                    ),
                    ChoiceChip(
                      label: Text(context.l10n.filterWatched),
                      selected: _filter == 'watched',
                      onSelected: (_) => setState(() => _filter = 'watched'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, idx) {
                final video = filtered[idx];
                final watched = watchedSet.contains(video.videoId);
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => VideoDetailScreen(video: video),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(12),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 96,
                              height: 64,
                              color: AppTheme.primaryIndigo.withValues(
                                alpha: 0.12,
                              ),
                              child: isOnline
                                  ? Image.network(
                                      video.thumbnailUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => const Icon(
                                        Icons.play_circle_fill,
                                        color: AppTheme.primaryIndigo,
                                        size: 32,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.play_circle_fill,
                                      color: AppTheme.primaryIndigo,
                                      size: 32,
                                    ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  video.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 10,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.access_time,
                                          size: 14,
                                          color: Colors.grey.shade600,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          ltr(video.duration),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall,
                                        ),
                                      ],
                                    ),
                                    Text(
                                      context.l10n.xpRewardBadge(
                                        formatNumber(video.xpReward, locale),
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: AppTheme.warningAmber,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    if (watched)
                                      Chip(
                                        visualDensity: VisualDensity.compact,
                                        backgroundColor: Colors.green.shade50,
                                        label: Text(
                                          context.l10n.watchedBadge,
                                          style: TextStyle(
                                            color: AppTheme.successGreen,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            watched
                                ? Icons.check_circle
                                : Icons.play_circle_outline,
                            color: watched
                                ? AppTheme.successGreen
                                : AppTheme.primaryIndigo,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class VideoDetailScreen extends ConsumerWidget {
  const VideoDetailScreen({super.key, required this.video});

  final VideoLesson video;

  Future<void> _launchVideo(BuildContext context) async {
    final uri = Uri.parse(video.youtubeUrl);
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.unableToOpenLink)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.unableToOpenLink)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider).languageCode;
    final progress = ref.watch(progressProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final settings = ref.watch(learningSettingsProvider);
    final audioSvc = ref.read(hiveAudioServiceProvider);
    final watched = progress.watchedVideoIds.contains(video.videoId);

    final practicePhrases = ref
        .read(lessonRepositoryProvider)
        .getVocabulary(kind: 'phrase')
        .take(3)
        .toList();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(context.l10n.videoClipsTitle),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 200,
                  width: double.infinity,
                  color: AppTheme.primaryDark,
                  child: isOnline
                      ? Image.network(
                          video.thumbnailUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.ondemand_video,
                            size: 64,
                            color: Colors.white54,
                          ),
                        )
                      : const Icon(
                          Icons.ondemand_video,
                          size: 64,
                          color: Colors.white54,
                        ),
                ),
                Material(
                  color: Colors.black54,
                  shape: const CircleBorder(),
                  child: IconButton(
                    iconSize: 48,
                    color: Colors.white,
                    icon: const Icon(Icons.play_arrow),
                    onPressed: () => _launchVideo(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            video.title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: Colors.grey),
              const SizedBox(width: 6),
              Text(ltr(video.duration)),
              const SizedBox(width: 16),
              Text(
                context.l10n.xpRewardBadge(
                  formatNumber(video.xpReward, locale),
                ),
                style: const TextStyle(
                  color: AppTheme.warningAmber,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _launchVideo(context),
            icon: const Icon(Icons.play_circle_filled),
            label: Text(context.l10n.watchVideoBtn),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(progressProvider.notifier).toggleVideoWatched(
                    video.videoId,
                    xpReward: video.xpReward,
                  );
            },
            icon: Icon(
              watched ? Icons.check_circle : Icons.check_circle_outline,
              color: watched ? AppTheme.successGreen : AppTheme.primaryIndigo,
            ),
            label: Text(
              watched
                  ? context.l10n.watchedBadge
                  : context.l10n.markAsWatchedBtn,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.videoShadowingTipsTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(context.l10n.videoShadowingTip1),
                  const SizedBox(height: 4),
                  Text(context.l10n.videoShadowingTip2),
                  const SizedBox(height: 4),
                  Text(context.l10n.videoShadowingTip3),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          for (final item in practicePhrases)
            VocabRow(
              item: item,
              showPronunciation: true,
              showTranslation: true,
              isAudioCached: audioSvc.hasCachedAudio(
                lang: 'en',
                accent: settings.accent,
                text: item.wordEn,
              ),
              onSpeak: () async {
                await audioSvc.speakEnglish(
                  item.wordEn,
                  british: settings.isBritish,
                  isOnline: isOnline,
                );
                ref.read(audioCacheStatsProvider.notifier).state =
                    audioSvc.getStats();
              },
            ),
        ],
      ),
    );
  }
}
