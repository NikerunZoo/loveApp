/// 恋爱日记模型 — diary 表
class DiaryEntry {
  final int? id;
  final String userId;
  final String coupleId;
  final String content;
  final String moodEmoji;
  final DateTime createdAt;

  DiaryEntry({
    this.id,
    required this.userId,
    required this.coupleId,
    required this.content,
    this.moodEmoji = '😊',
    required this.createdAt,
  });

  factory DiaryEntry.fromSupabase(Map<String, dynamic> json) {
    return DiaryEntry(
      id: json['id'],
      userId: json['user_id'] ?? '',
      coupleId: json['couple_id']?.toString() ?? '',
      content: json['content'] ?? '',
      moodEmoji: json['mood_emoji'] ?? '😊',
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toSupabaseJson() => {
        'user_id': userId,
        'couple_id': coupleId,
        'content': content,
        'mood_emoji': moodEmoji,
      };
}
