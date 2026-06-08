import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:love_app/models/love_note.dart';
import 'package:love_app/utils/app_logger.dart';

/// 纸条服务 — Supabase 数据库 CRUD
///
/// 对比之前的 LeanCloud:
///   之前: 手写 HTTP GET /1.1/classes/Note?where=... + jsonDecode + 手动构造 Pointer
///   现在: supabase.from('note').select().eq('to_user_id', userId)
class NoteService {
  final _db = Supabase.instance.client;

  /// 发送纸条
  Future<void> send(LoveNote note) async {
    AppLogger.start('[NoteService] send', params: {'toUserId': note.toUserId, 'contentLength': note.content.length});
    try {
      await _db.from('note').insert({
        'from_user_id': note.fromUserId,
        'from_user_name': note.fromUserName,
        'to_user_id': note.toUserId,
        'content': note.content,
        'is_read': false,
        'is_starred': false,
      });
      AppLogger.log('[NoteService] send 发送成功');
    } catch (e) {
      AppLogger.error('[NoteService] send', e, params: {'toUserId': note.toUserId});
      rethrow;
    }
  }

  /// 获取收到的纸条
  Future<List<LoveNote>> getReceived(String userId) async {
    AppLogger.start('[NoteService] getReceived', params: {'userId': userId});
    try {
      final results = await _db
          .from('note')
          .select()
          .eq('to_user_id', userId)
          .order('created_at', ascending: false)
          .limit(50);
      AppLogger.log('[NoteService] getReceived', result: '${results.length}条');
      return results.map((j) => LoveNote.fromSupabase(j)).toList();
    } catch (e) {
      AppLogger.error('[NoteService] getReceived', e, params: {'userId': userId});
      rethrow;
    }
  }

  /// 获取发出的纸条
  Future<List<LoveNote>> getSent(String userId) async {
    AppLogger.start('[NoteService] getSent', params: {'userId': userId});
    try {
      final results = await _db
          .from('note')
          .select()
          .eq('from_user_id', userId)
          .order('created_at', ascending: false)
          .limit(50);
      AppLogger.log('[NoteService] getSent', result: '${results.length}条');
      return results.map((j) => LoveNote.fromSupabase(j)).toList();
    } catch (e) {
      AppLogger.error('[NoteService] getSent', e, params: {'userId': userId});
      rethrow;
    }
  }

  /// 标记已读
  Future<void> markRead(int noteId) async {
    AppLogger.start('[NoteService] markRead', params: {'noteId': noteId});
    try {
      await _db.from('note').update({'is_read': true}).eq('id', noteId);
      AppLogger.log('[NoteService] markRead 已读成功');
    } catch (e) {
      AppLogger.error('[NoteService] markRead', e, params: {'noteId': noteId});
      rethrow;
    }
  }

  /// 切换收藏
  Future<void> toggleStar(int noteId, bool current) async {
    AppLogger.start('[NoteService] toggleStar', params: {'noteId': noteId, 'current': current});
    try {
      await _db
          .from('note')
          .update({'is_starred': !current})
          .eq('id', noteId);
      AppLogger.log('[NoteService] toggleStar', result: '新状态=${!current}');
    } catch (e) {
      AppLogger.error('[NoteService] toggleStar', e, params: {'noteId': noteId});
      rethrow;
    }
  }
}
