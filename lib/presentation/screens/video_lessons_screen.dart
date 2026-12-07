import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/core/utils/bidi_utils.dart';
import 'package:my_app/data/models/video_lesson_model.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:my_app/presentation/providers/app_providers.dart';
import 'package:my_app/presentation/widgets/in_app_youtube_player.dart';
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

class VideoDetailScreen extends ConsumerStatefulWidget {
  const VideoDetailScreen({super.key, required this.video});

  final VideoLesson video;

  @override
  ConsumerState<VideoDetailScreen> createState() => _VideoDetailScreenState();
}

class _VideoDetailScreenState extends ConsumerState<VideoDetailScreen> {
  late VideoLesson _currentVideo;

  @override
  void initState() {
    super.initState();
    _currentVideo = widget.video;
  }

  Future<void> _launchExternalVideo(BuildContext context) async {
    final uri = Uri.parse(_currentVideo.youtubeUrl);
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
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider).languageCode;
    final progress = ref.watch(progressProvider);
    final isOnline = ref.watch(isOnlineProvider);
    final settings = ref.watch(learningSettingsProvider);
    final audioSvc = ref.read(hiveAudioServiceProvider);
    final allVideos = ref.read(lessonRepositoryProvider).getVideos();
    final watched = progress.watchedVideoIds.contains(_currentVideo.videoId);

    final currentPos =
        allVideos.indexWhere((v) => v.videoId == _currentVideo.videoId);
    final hasPrev = currentPos > 0;
    final hasNext = currentPos >= 0 && currentPos + 1 < allVideos.length;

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
          InAppYouTubePlayer(
            videoId: _currentVideo.videoId,
            thumbnailUrl: _currentVideo.thumbnailUrl,
            isOnline: isOnline,
            onOpenExternal: () => _launchExternalVideo(context),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.play_circle_filled,
                size: 18,
                color: AppTheme.primaryIndigo,
              ),
              const SizedBox(width: 6),
              Text(
                context.l10n.videoPlayingInApp,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppTheme.primaryIndigo,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const Spacer(),
              if (hasPrev)
                IconButton(
                  icon: const Icon(Icons.skip_previous),
                  onPressed: () => setState(
                    () => _currentVideo = allVideos[currentPos - 1],
                  ),
                ),
              if (hasNext)
                IconButton(
                  icon: const Icon(Icons.skip_next),
                  onPressed: () => setState(
                    () => _currentVideo = allVideos[currentPos + 1],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _currentVideo.title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: Colors.grey),
              const SizedBox(width: 6),
              Text(ltr(_currentVideo.duration)),
              const SizedBox(width: 16),
              Text(
                context.l10n.xpRewardBadge(
                  formatNumber(_currentVideo.xpReward, locale),
                ),
                style: const TextStyle(
                  color: AppTheme.warningAmber,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    await ref.read(progressProvider.notifier).toggleVideoWatched(
                          _currentVideo.videoId,
                          xpReward: _currentVideo.xpReward,
                        );
                  },
                  icon: Icon(
                    watched ? Icons.check_circle : Icons.check_circle_outline,
                  ),
                  label: Text(
                    watched
                        ? context.l10n.watchedBadge
                        : context.l10n.markAsWatchedBtn,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () => _launchExternalVideo(context),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text(context.l10n.openInYoutubeBtn),
              ),
            ],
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
