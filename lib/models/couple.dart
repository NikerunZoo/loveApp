import 'love_user.dart';

/// 情侣关系模型 — 映射 LeanCloud 的 Couple 表
///
/// 字段:
///   startDate = 在一起日期（2025-07-20）
///   user1 = 创建配对的用户
///   user2 = 加入配对的用户
class Couple {
  final String objectId;
  final DateTime startDate;       // DateTime = Java 的 Date + Calendar
  final LoveUser? user1;          // 创建配对的人
  final LoveUser? user2;          // 加入配对的人
  final String? pairCode;         // 6位配对码

  Couple({
    required this.objectId,
    required this.startDate,
    this.user1,
    this.user2,
    this.pairCode,
  });

  /// 从 JSON 创建 — LeanCloud 的 Date 类型是 { __type: 'Date', iso: '...' }
  factory Couple.fromJson(Map<String, dynamic> json) {
    return Couple(
      objectId: json['objectId'] ?? '',
      startDate: DateTime.parse(json['startDate']['iso']),
      // user1/user2 可能是嵌套的 User 对象（?include= 查询时）
      user1: json['user1'] != null ? LoveUser.fromJson(json['user1']) : null,
      user2: json['user2'] != null ? LoveUser.fromJson(json['user2']) : null,
      pairCode: json['pairCode'],
    );
  }

  /// 计算在一起天数 — Dart 的 getter，直接访问: couple.daysTogether
  /// difference().inDays = Java 的 ChronoUnit.DAYS.between()
  int get daysTogether => DateTime.now().difference(startDate).inDays;
}
