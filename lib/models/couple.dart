import 'love_user.dart';

/// 情侣关系模型 — Supabase couple 表
class Couple {
  final String id;
  final DateTime startDate;
  final LoveUser? user1;
  final LoveUser? user2;

  Couple({
    required this.id,
    required this.startDate,
    this.user1,
    this.user2,
  });

  /// 从 Supabase 查询结果创建（joined profiles 数据是嵌套 JSON）
  factory Couple.fromSupabase(Map<String, dynamic> json) {
    return Couple(
      id: json['id'].toString(),
      startDate: DateTime.parse(json['start_date']),
      user1: json['user1'] != null
          ? LoveUser(
              id: json['user1']['id'] ?? '',
              nickname: json['user1']['nickname'],
              moodEmoji: json['user1']['mood_emoji'],
            )
          : null,
      user2: json['user2'] != null
          ? LoveUser(
              id: json['user2']['id'] ?? '',
              nickname: json['user2']['nickname'],
              moodEmoji: json['user2']['mood_emoji'],
            )
          : null,
    );
  }

  int get daysTogether => DateTime.now().difference(startDate).inDays;
}
