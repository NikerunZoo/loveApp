import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:love_app/models/anniversary.dart';
import 'package:love_app/utils/app_logger.dart';

/// 纪念日服务 — Supabase anniversary 表 CRUD
class AnniversaryService {
  final _db = Supabase.instance.client;

  /// 获取情侣的所有纪念日
  Future<List<Anniversary>> getByCouple(String coupleId) async {
    AppLogger.start('[AnniversaryService] getByCouple', params: {'coupleId': coupleId});
    try {
      final results = await _db
          .from('anniversary')
          .select()
          .eq('couple_id', coupleId)
          .order('date', ascending: true);
      final list = results.map((j) => Anniversary.fromSupabase(j)).toList();
      AppLogger.log('[AnniversaryService] getByCouple', result: '${list.length}条');
      return list;
    } catch (e) {
      AppLogger.error('[AnniversaryService] getByCouple', e, params: {'coupleId': coupleId});
      return [];
    }
  }

  /// 添加纪念日
  Future<void> add(Anniversary anniversary) async {
    AppLogger.start('[AnniversaryService] add', params: {'title': anniversary.title});
    try {
      await _db.from('anniversary').insert(anniversary.toSupabaseJson());
      AppLogger.log('[AnniversaryService] add 成功');
    } catch (e) {
      AppLogger.error('[AnniversaryService] add', e, params: {'title': anniversary.title});
      rethrow;
    }
  }

  /// 删除纪念日
  Future<void> delete(int id) async {
    AppLogger.start('[AnniversaryService] delete', params: {'id': id});
    try {
      await _db.from('anniversary').delete().eq('id', id);
      AppLogger.log('[AnniversaryService] delete 成功');
    } catch (e) {
      AppLogger.error('[AnniversaryService] delete', e, params: {'id': id});
      rethrow;
    }
  }
}
