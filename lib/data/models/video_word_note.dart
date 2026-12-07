class VideoWordNote {
  const VideoWordNote({
    required this.id,
    required this.videoId,
    required this.videoTitle,
    required this.wordEn,
    required this.meaningAr,
    required this.createdAtIso,
  });

  final String id;
  final String videoId;
  final String videoTitle;
  final String wordEn;
  final String meaningAr;
  final String createdAtIso;

  Map<String, dynamic> toMap() => {
        'id': id,
        'video_id': videoId,
        'video_title': videoTitle,
        'word_en': wordEn,
        'meaning_ar': meaningAr,
        'created_at': createdAtIso,
      };

  factory VideoWordNote.fromMap(Map<dynamic, dynamic> map) {
    return VideoWordNote(
      id: (map['id'] as String?) ?? '',
      videoId: (map['video_id'] as String?) ?? '',
      videoTitle: (map['video_title'] as String?) ?? '',
      wordEn: (map['word_en'] as String?) ?? '',
      meaningAr: (map['meaning_ar'] as String?) ?? '',
      createdAtIso: (map['created_at'] as String?) ?? '',
    );
  }
}
