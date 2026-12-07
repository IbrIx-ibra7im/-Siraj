class VideoLesson {
  const VideoLesson({
    required this.index,
    required this.videoId,
    required this.title,
    required this.duration,
    required this.playlistId,
    this.xpReward = 30,
  });

  final int index;
  final String videoId;
  final String title;
  final String duration;
  final String playlistId;
  final int xpReward;

  String get youtubeUrl =>
      'https://www.youtube.com/watch?v=$videoId&list=$playlistId';

  String get thumbnailUrl =>
      'https://img.youtube.com/vi/$videoId/hqdefault.jpg';

  Map<String, dynamic> toMap() => {
        'index': index,
        'video_id': videoId,
        'title': title,
        'duration': duration,
        'playlist_id': playlistId,
        'xp_reward': xpReward,
      };

  factory VideoLesson.fromMap(Map<dynamic, dynamic> map) {
    return VideoLesson(
      index: (map['index'] as num).toInt(),
      videoId: map['video_id'] as String,
      title: map['title'] as String,
      duration: (map['duration'] as String?) ?? '',
      playlistId: (map['playlist_id'] as String?) ??
          'PL7RXyVrw1DQvmW3pN1_mGY4uPqP2auOHv',
      xpReward: (map['xp_reward'] as num?)?.toInt() ?? 30,
    );
  }
}
