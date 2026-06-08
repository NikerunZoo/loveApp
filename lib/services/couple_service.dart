import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:love_app/utils/app_logger.dart';

/// 情侣关系服务 — Supabase 数据库 CRUD
///
/// 对比之前的 LeanCloud:
///   之前: 手写 POST/GET /1.1/classes/Couple + __type: Pointer + jsonDecode
///   现在: supabase.from('couple').insert({...}) 一行搞定！
class CoupleService {
  final _db = Supabase.instance.client;

  /// 生成6位配对码
  String generatePairCode() {
    return (100000 + Random().nextInt(900000)).toString();
  }

  /// 创建情侣关系
  Future<Map<String, dynamic>> createCouple({
    required String userId,
    required String startDate,
  }) async {
    AppLogger.start('[CoupleService] createCouple', params: {'userId': userId, 'startDate': startDate});
    try {
      // 验证用户存在
      final userExists = await _db.from('profiles').select('id').eq('id', userId);
      if (userExists.isEmpty) throw Exception('用户不存在，请先注册');

      final code = generatePairCode();
      final expiry = DateTime.now().add(const Duration(minutes: 3)).toIso8601String();

      final result = await _db.from('couple').insert({
        'start_date': startDate,
        'user1_id': userId,
        'pair_code': code,
        'pair_code_expiry': expiry,
      }).select().single();

      await _db.from('profiles').update({
        'couple_id': result['id'],
      }).eq('id', userId);

      AppLogger.log('[CoupleService] createCouple 创建成功',
          result: 'coupleId=${result['id']}, pairCode=$code');
      return {...result, 'pairCode': code};
    } catch (e) {
      AppLogger.error('[CoupleService] createCouple', e, params: {'userId': userId});
      rethrow;
    }
  }

  /// 通过配对码加入
  Future<void> joinByCode({
    required String code,
    required String userId,
  }) async {
    AppLogger.start('[CoupleService] joinByCode', params: {'code': code, 'userId': userId});
    try {
      final results = await _db.from('couple').select().eq('pair_code', code);
      if (results.isEmpty) throw Exception('配对码无效');

      final couple = results.first;
      // 不能加入自己创建的配对
      if (couple['user1_id'] == userId) throw Exception('不能自己和自己配对');
      // 验证当前用户是已注册的合法用户
      final userExists = await _db.from('profiles').select('id').eq('id', userId);
      if (userExists.isEmpty) throw Exception('用户不存在，请先注册');
      // 验证创建配对的用户是合法用户
      final creatorExists = await _db.from('profiles').select('id').eq('id', couple['user1_id']);
      if (creatorExists.isEmpty) throw Exception('创建配对的用户已注销');
      final expiry = DateTime.parse(couple['pair_code_expiry']);
      if (DateTime.now().isAfter(expiry)) throw Exception('配对码已过期');
      if (couple['user2_id'] != null) throw Exception('该关系已有两人');

      await _db.from('couple').update({
        'user2_id': userId,
      }).eq('id', couple['id']);

      await _db.from('profiles').update({
        'couple_id': couple['id'],
      }).eq('id', userId);

      AppLogger.log('[CoupleService] joinByCode 加入成功', result: 'coupleId=${couple['id']}');
    } catch (e) {
      AppLogger.error('[CoupleService] joinByCode', e, params: {'code': code, 'userId': userId});
      rethrow;
    }
  }

  /// 获取情侣关系（含双方信息）
  Future<Map<String, dynamic>?> getCouple(String coupleId) async {
    AppLogger.start('[CoupleService] getCouple', params: {'coupleId': coupleId});
    try {
      final results = await _db.from('couple').select('*, user1:profiles!couple_user1_id_fkey(id,nickname,mood_emoji), user2:profiles!couple_user2_id_fkey(id,nickname,mood_emoji)').eq('id', coupleId);
      final result = results.isNotEmpty ? results.first : null;
      AppLogger.log('[CoupleService] getCouple', result: result != null ? 'found' : 'not_found');
      return result;
    } catch (e) {
      AppLogger.error('[CoupleService] getCouple', e, params: {'coupleId': coupleId});
      return null;
    }
  }

  /// 查询当前用户所属的 couple
  Future<String?> getMyCoupleId(String userId) async {
    AppLogger.start('[CoupleService] getMyCoupleId', params: {'userId': userId});
    try {
      final results = await _db.from('profiles').select('couple_id').eq('id', userId);
      if (results.isEmpty) {
        AppLogger.log('[CoupleService] getMyCoupleId profile不存在');
        return null;
      }
      final coupleId = results.first['couple_id']?.toString();
      AppLogger.log('[CoupleService] getMyCoupleId', result: coupleId ?? '无配对');
      return coupleId;
    } catch (e) {
      AppLogger.error('[CoupleService] getMyCoupleId', e, params: {'userId': userId});
      return null;
    }
  }

  /// 更新纪念日（我们在一起的日子）
  Future<void> updateStartDate(String coupleId, String newDate) async {
    AppLogger.start('[CoupleService] updateStartDate', params: {'coupleId': coupleId, 'newDate': newDate});
    try {
      await _db.from('couple').update({'start_date': newDate}).eq('id', coupleId);
      AppLogger.log('[CoupleService] updateStartDate 成功');
    } catch (e) {
      AppLogger.error('[CoupleService] updateStartDate', e);
      rethrow;
    }
  }
}
