/// 小纸条模型 — Supabase note 表
class LoveNote {
  final int? id;               // Supabase 自增主键（int 类型）
  final String fromUserId;     // 发送者 UUID
  final String fromUserName;   // 发送者昵称
  final String toUserId;       // 接收者 UUID
  final String content;        // 纸条内容
  final bool isRead;
  final bool isStarred;
  final DateTime createdAt;

  LoveNote({
    this.id,
    required this.fromUserId,
    required this.fromUserName,
    required this.toUserId,
    required this.content,
    this.isRead = false,
    this.isStarred = false,
    required this.createdAt,
  });

  /// 从 Supabase 查询结果创建（snake_case 字段名）
  factory LoveNote.fromSupabase(Map<String, dynamic> json) {
    return LoveNote(
      id: json['id'],
      fromUserId: json['from_user_id'] ?? '',
      fromUserName: json['from_user_name'] ?? '',
      toUserId: json['to_user_id'] ?? '',
      content: json['content'] ?? '',
      isRead: json['is_read'] ?? false,
      isStarred: json['is_starred'] ?? false,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }
}
