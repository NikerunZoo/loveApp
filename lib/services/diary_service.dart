import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:love_app/models/diary_entry.dart';
import 'package:love_app/utils/app_logger.dart';

/// 恋爱日记服务 — diary 表 CRUD
class DiaryService {
  final _db = Supabase.instance.client;

  /// 获取情侣的所有日记（按时间倒序）
  Future<List<DiaryEntry>> getByCouple(String coupleId) async {
    AppLogger.start('[DiaryService] getByCouple', params: {'coupleId': coupleId});
    try {
      final results = await _db
          .from('diary')
          .select()
          .eq('couple_id', coupleId)
          .order('created_at', ascending: false)
          .limit(100);
      final list = results.map((j) => DiaryEntry.fromSupabase(j)).toList();
      AppLogger.log('[DiaryService] getByCouple', result: '${list.length}条');
      return list;
    } catch (e) {
      AppLogger.error('[DiaryService] getByCouple', e, params: {'coupleId': coupleId});
      return [];
    }
  }

  /// 写日记
  Future<void> add(DiaryEntry entry) async {
    AppLogger.start('[DiaryService] add',
        params: {'contentLength': entry.content.length, 'mood': entry.moodEmoji});
    try {
      await _db.from('diary').insert(entry.toSupabaseJson());
      AppLogger.log('[DiaryService] add 成功');
    } catch (e) {
      AppLogger.error('[DiaryService] add', e);
      rethrow;
    }
  }

  /// 删除日记（仅自己）
  Future<void> delete(int id, String userId) async {
    AppLogger.start('[DiaryService] delete', params: {'id': id, 'userId': userId});
    try {
      await _db.from('diary').delete().eq('id', id).eq('user_id', userId);
      AppLogger.log('[DiaryService] delete 成功');
    } catch (e) {
      AppLogger.error('[DiaryService] delete', e, params: {'id': id});
      rethrow;
    }
  }
}
