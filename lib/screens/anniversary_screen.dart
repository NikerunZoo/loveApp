import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:love_app/config/app_colors.dart';
import 'package:love_app/providers/auth_provider.dart';

/// 纪念日页面 — 预设列表 + 倒计时天数
///
/// V1.1 将增加添加/编辑功能，当前为预设纪念日
class AnniversaryScreen extends StatelessWidget {
  const AnniversaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final startDate = auth.couple?.startDate ?? DateTime(2025, 7, 20);

    // 预设纪念日数据
    final anniversaries = [
      _AnniversaryItem('我们在一起', startDate, '💕'),
      _AnniversaryItem('认识纪念日', startDate.subtract(const Duration(days: 30)), '👋'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('纪念日')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: anniversaries.length,
        itemBuilder: (context, index) {
          final a = anniversaries[index];
          final now = DateTime.now();
          // 计算下一个纪念日
          var nextDate = DateTime(now.year, a.date.month, a.date.day);
          if (nextDate.isBefore(now)) {
            nextDate = DateTime(now.year + 1, a.date.month, a.date.day);
          }
          final daysLeft = nextDate.difference(now).inDays;
          final yearCount = now.year - a.date.year;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                    color: AppColors.light.withOpacity(0.4), blurRadius: 4)
              ],
            ),
            child: Row(
              children: [
                Text(a.emoji, style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.title,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(
                        '${a.date.year}.${a.date.month.toString().padLeft(2, '0')}.${a.date.day.toString().padLeft(2, '0')}  ·  第 $yearCount 年',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textLight),
                      ),
                    ],
                  ),
                ),
                // 倒计时标签
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: AppColors.gradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '还剩 $daysLeft 天',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// 纪念日数据类（仅本文件使用）
class _AnniversaryItem {
  final String title;
  final DateTime date;
  final String emoji;
  _AnniversaryItem(this.title, this.date, this.emoji);
}
