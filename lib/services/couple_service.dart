import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';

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
    final code = generatePairCode();
    final expiry = DateTime.now().add(const Duration(minutes: 3)).toIso8601String();

    // Supabase 的 insert 自动处理类型转换（不需要 __type: Pointer 了！）
    final result = await _db.from('couple').insert({
      'start_date': startDate,
      'user1_id': userId,
      'pair_code': code,
      'pair_code_expiry': expiry,
    }).select().single();

    // 更新用户绑定 coupleId
    await _db.from('profiles').update({
      'couple_id': result['id'],
    }).eq('id', userId);

    return {...result, 'pairCode': code};
  }

  /// 通过配对码加入
  Future<void> joinByCode({
    required String code,
    required String userId,
  }) async {
    // 查找配对码
    final results = await _db.from('couple').select().eq('pair_code', code);
    if (results.isEmpty) throw Exception('配对码无效');

    final couple = results.first;
    final expiry = DateTime.parse(couple['pair_code_expiry']);
    if (DateTime.now().isAfter(expiry)) throw Exception('配对码已过期');
    if (couple['user2_id'] != null) throw Exception('该关系已有两人');

    // 更新 Couple 的 user2
    await _db.from('couple').update({
      'user2_id': userId,
    }).eq('id', couple['id']);

    // 更新当前用户
    await _db.from('profiles').update({
      'couple_id': couple['id'],
    }).eq('id', userId);
  }

  /// 获取情侣关系（含双方信息）
  Future<Map<String, dynamic>?> getCouple(String coupleId) async {
    final results = await _db.from('couple').select('*, user1:profiles!couple_user1_id_fkey(id,nickname,mood_emoji), user2:profiles!couple_user2_id_fkey(id,nickname,mood_emoji)').eq('id', coupleId);
    return results.isNotEmpty ? results.first : null;
  }

  /// 查询当前用户所属的 couple
  Future<String?> getMyCoupleId(String userId) async {
    final results = await _db.from('profiles').select('couple_id').eq('id', userId).single();
    return results['couple_id']?.toString();
  }
}
