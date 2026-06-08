/// 纪念日模型 — 映射 LeanCloud 的 Anniversary 表
///
/// 功能: 纪念日列表、倒计时、重复提醒
class Anniversary {
  final String? objectId;
  final String title;          // 名称：在一起、她生日、情人节
  final DateTime date;         // 日期
  final String repeatType;     // 重复：yearly(每年) / monthly(每月) / once(一次)
  final int reminderDays;      // 提前几天提醒（默认3天）
  final String coupleId;       // 属于哪对情侣

  Anniversary({
    this.objectId,
    required this.title,
    required this.date,
    this.repeatType = 'yearly',
    this.reminderDays = 3,
    required this.coupleId,
  });

  /// 从 JSON 创建
  factory Anniversary.fromJson(Map<String, dynamic> json) {
    return Anniversary(
      objectId: json['objectId'],
      title: json['title'] ?? '',
      date: DateTime.parse(json['date']['iso']),
      repeatType: json['repeatType'] ?? 'yearly',
      reminderDays: json['reminderDays'] ?? 3,
      coupleId: json['coupleId']?['objectId'] ?? json['coupleId'] ?? '',
    );
  }

  /// 转为创建格式 — LeanCloud Pointer + Date 类型
  Map<String, dynamic> toCreateJson() => {
        'title': title,
        'date': {
          '__type': 'Date',
          'iso': '${date.toIso8601String().split('T')[0]}T00:00:00.000Z',
        },
        'repeatType': repeatType,
        'reminderDays': reminderDays,
        'couple': {
          '__type': 'Pointer',
          'className': 'Couple',
          'objectId': coupleId,
        },
      };

  /// 距离下一个纪念日还剩几天 — Dart getter
  int get daysUntil {
    final now = DateTime.now();
    // 今年的纪念日
    var nextDate = DateTime(now.year, date.month, date.day);
    // 如果今年已经过了，跳到明年/下月
    if (nextDate.isBefore(now) || nextDate.isAtSameMomentAs(now)) {
      if (repeatType == 'yearly') {
        nextDate = DateTime(now.year + 1, date.month, date.day);
      } else if (repeatType == 'monthly') {
        nextDate = DateTime(now.year, now.month + 1, date.day);
      }
    }
    return nextDate.difference(now).inDays;
  }
}
