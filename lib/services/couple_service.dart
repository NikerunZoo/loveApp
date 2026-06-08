import 'dart:math';                               // Random 生成配对码
import 'package:love_app/config/leancloud_init.dart'; // LeanCloud HTTP 请求

/// 情侣关系服务 — 创建配对、加入配对、查询关系
/// Couple 是 LeanCloud 的自定义表（Class），存储两人关系数据
///
/// 配对流程:
///   1. 你的手机 → createCouple() → 生成6位码 + 二维码
///   2. 她的手机 → joinByCode() → 输入6位码 → 绑定关系
class CoupleService {
  /// 生成6位随机配对码，3分钟有效
  static String generatePairCode() {
    // 100000 ~ 999999 之间的随机整数
    return (100000 + Random().nextInt(900000)).toString();
  }

  /// 创建情侣关系 — 你是 user1
  ///
  /// 参数:
  ///   userId = 当前用户的 LeanCloud objectId
  ///   sessionToken = 登录凭证
  ///   startDate = 在一起日期，格式 "2025-07-20"
  ///
  /// 返回: { objectId, pairCode, ... }
  static Future<Map<String, dynamic>> createCouple({
    required String userId,
    required String sessionToken,
    required String startDate,
  }) async {
    final code = generatePairCode();
    // Dart 的 DateTime 操作 — 对比 Java 的 Calendar
    final expiry = DateTime.now()
        .add(const Duration(minutes: 3))
        .toIso8601String();

    // 1. 在 Couple 表创建一条记录
    //    __type: 'Pointer' = LeanCloud 的关联字段，类似外键
    //    __type: 'Date'   = LeanCloud 的日期类型
    final couple = await LeanCloudAPI.post('/1.1/classes/Couple', {
      'startDate': {
        '__type': 'Date',
        'iso': '${startDate}T00:00:00.000Z',
      },
      'user1': {
        '__type': 'Pointer',
        'className': '_User',
        'objectId': userId,
      },
      'pairCode': code,
      'pairCodeExpiry': {'__type': 'Date', 'iso': expiry},
    });

    // 2. 更新当前用户，绑定 coupleId
    await LeanCloudAPI.put(
      '/1.1/users/$userId',
      {'coupleId': couple['objectId']},
      extraHeaders: {'X-LC-Session': sessionToken},
    );

    // 3. 返回配对的 code，用于显示和生成二维码
    //    ... = Dart 的展开运算符，类似 Java Map.putAll()
    return {...couple, 'pairCode': code};
  }

  /// 通过配对码加入 — 你是 user2
  static Future<Map<String, dynamic>> joinByCode({
    required String code,
    required String userId,
    required String sessionToken,
  }) async {
    // 1. 在 Couple 表中查找匹配的配对码
    //    ?where= 是 LeanCloud 的查询语法，类似 SQL WHERE
    final result = await LeanCloudAPI.get(
      '/1.1/classes/Couple?where={"pairCode":"$code"}',
      extraHeaders: {'X-LC-Session': sessionToken},
    );

    final results = result['results'] as List;
    if (results.isEmpty) throw Exception('配对码无效');

    final couple = results[0] as Map<String, dynamic>;

    // 2. 检查是否过期
    final expiryStr = couple['pairCodeExpiry']['iso'] as String;
    // DateTime.parse = Java 的 SimpleDateFormat.parse()
    final expiry = DateTime.parse(expiryStr);
    // isAfter() = Java 的 date.after()
    if (DateTime.now().isAfter(expiry)) throw Exception('配对码已过期');

    // 3. 检查是否已有两个人
    if (couple['user2'] != null) throw Exception('该关系已有两人');

    // 4. 把当前用户设为 user2
    await LeanCloudAPI.put(
      '/1.1/classes/Couple/${couple['objectId']}',
      {
        'user2': {
          '__type': 'Pointer',
          'className': '_User',
          'objectId': userId,
        },
      },
      extraHeaders: {'X-LC-Session': sessionToken},
    );

    // 5. 更新当前用户的 coupleId
    await LeanCloudAPI.put(
      '/1.1/users/$userId',
      {'coupleId': couple['objectId']},
      extraHeaders: {'X-LC-Session': sessionToken},
    );

    return couple;
  }

  /// 获取情侣关系信息（包含双方用户数据）
  /// ?include=user1,user2 = LeanCloud 的联表查询，返回完整用户对象
  static Future<Map<String, dynamic>> getCouple({
    required String coupleId,
    required String sessionToken,
  }) async {
    return await LeanCloudAPI.get(
      '/1.1/classes/Couple/$coupleId?include=user1,user2',
      extraHeaders: {'X-LC-Session': sessionToken},
    );
  }
}
