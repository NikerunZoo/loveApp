import 'package:supabase_flutter/supabase_flutter.dart';

/// 用户模型 — Supabase auth.users + public.profiles
class LoveUser {
  final String id;          // Supabase UUID
  final String? nickname;
  final String? phone;
  final String? coupleId;
  final String? moodEmoji;

  LoveUser({
    required this.id,
    this.nickname,
    this.phone,
    this.coupleId,
    this.moodEmoji,
  });

  /// 从 Supabase User 对象创建
  /// [nickname] 和 [moodEmoji] 优先从 profiles 表传入，fallback 到 auth metadata
  factory LoveUser.fromSupabase(User user, {String? nickname, String? moodEmoji}) {
    return LoveUser(
      id: user.id,
      nickname: nickname ?? user.userMetadata?['nickname'],
      phone: user.phone,
      moodEmoji: moodEmoji ?? user.userMetadata?['mood_emoji'],
    );
  }
}
