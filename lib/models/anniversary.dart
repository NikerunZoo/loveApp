/// 纪念日模型 — Supabase anniversary 表
///
/// 功能: 纪念日列表、倒计时、重复提醒
class Anniversary {
  final int? id;               // Supabase 自增主键
  final String title;          // 名称：在一起、她生日、情人节
  final DateTime date;         // 日期
  final String repeatType;     // 重复：yearly(每年) / monthly(每月) / once(一次)
  final int reminderDays;      // 提前几天提醒（默认3天）
  final String coupleId;       // 属于哪对情侣

  Anniversary({
    this.id,
    required this.title,
    required this.date,
    this.repeatType = 'yearly',
    this.reminderDays = 3,
    required this.coupleId,
  });

  /// 从 Supabase 查询结果创建
  factory Anniversary.fromSupabase(Map<String, dynamic> json) {
    return Anniversary(
      id: json['id'],
      title: json['title'] ?? '',
      date: DateTime.parse(json['date']),
      repeatType: json['repeat_type'] ?? 'yearly',
      reminderDays: json['reminder_days'] ?? 3,
      coupleId: json['couple_id']?.toString() ?? '',
    );
  }

  /// 转为 Supabase insert/update 格式
  Map<String, dynamic> toSupabaseJson() => {
        if (id != null) 'id': id,
        'title': title,
        'date': date.toIso8601String(),
        'repeat_type': repeatType,
        'reminder_days': reminderDays,
        'couple_id': coupleId,
      };

  /// 距离下一个纪念日还剩几天 — Dart getter
  int get daysUntil {
    final now = DateTime.now();
    var nextDate = DateTime(now.year, date.month, date.day);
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
