import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:love_app/models/love_note.dart';

/// 纸条服务 — Supabase 数据库 CRUD
///
/// 对比之前的 LeanCloud:
///   之前: 手写 HTTP GET /1.1/classes/Note?where=... + jsonDecode + 手动构造 Pointer
///   现在: supabase.from('note').select().eq('to_user_id', userId)
class NoteService {
  final _db = Supabase.instance.client;

  /// 发送纸条
  Future<void> send(LoveNote note) async {
    await _db.from('note').insert({
      'from_user_id': note.fromUserId,
      'to_user_id': note.toUserId,
      'content': note.content,
      'is_read': false,
      'is_starred': false,
    });
  }

  /// 获取收到的纸条
  Future<List<LoveNote>> getReceived(String userId) async {
    final results = await _db
        .from('note')
        .select()
        .eq('to_user_id', userId)
        .order('created_at', ascending: false)
        .limit(50);
    return results.map((j) => LoveNote.fromSupabase(j)).toList();
  }

  /// 获取发出的纸条
  Future<List<LoveNote>> getSent(String userId) async {
    final results = await _db
        .from('note')
        .select()
        .eq('from_user_id', userId)
        .order('created_at', ascending: false)
        .limit(50);
    return results.map((j) => LoveNote.fromSupabase(j)).toList();
  }

  /// 标记已读
  Future<void> markRead(int noteId) async {
    await _db.from('note').update({'is_read': true}).eq('id', noteId);
  }

  /// 切换收藏
  Future<void> toggleStar(int noteId, bool current) async {
    await _db
        .from('note')
        .update({'is_starred': !current})
        .eq('id', noteId);
  }
}
