class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.titleAr,
    required this.titleEn,
    required this.bodyAr,
    required this.bodyEn,
    required this.date,
    this.actionUrl = '',
  });

  final String id;
  final String type; // 'info' | 'lesson' | 'video' | 'update' | 'warning'
  final String titleAr;
  final String titleEn;
  final String bodyAr;
  final String bodyEn;
  final String date;
  final String actionUrl;

  String titleFor(String locale) =>
      locale == 'ar' ? (titleAr.isNotEmpty ? titleAr : titleEn) : (titleEn.isNotEmpty ? titleEn : titleAr);

  String bodyFor(String locale) =>
      locale == 'ar' ? (bodyAr.isNotEmpty ? bodyAr : bodyEn) : (bodyEn.isNotEmpty ? bodyEn : bodyAr);

  DateTime? get parsedDate => DateTime.tryParse(date);

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'title_ar': titleAr,
        'title_en': titleEn,
        'body_ar': bodyAr,
        'body_en': bodyEn,
        'date': date,
        'action_url': actionUrl,
      };

  factory AppNotification.fromMap(Map<dynamic, dynamic> map) {
    return AppNotification(
      id: (map['id'] as String?) ?? '',
      type: (map['type'] as String?) ?? 'info',
      titleAr: (map['title_ar'] as String?) ?? '',
      titleEn: (map['title_en'] as String?) ?? '',
      bodyAr: (map['body_ar'] as String?) ?? '',
      bodyEn: (map['body_en'] as String?) ?? '',
      date: (map['date'] as String?) ?? '',
      actionUrl: (map['action_url'] as String?) ?? '',
    );
  }
}
