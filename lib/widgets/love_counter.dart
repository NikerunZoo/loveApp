import 'package:flutter/material.dart';
import 'package:love_app/config/app_colors.dart';

/// 恋爱天数计时器 — 首页顶部的大数字
///
/// StatelessWidget = 内容不变的 Widget（由父 Widget 传参数进来）
/// 对比 WMS: 一个自定义 View，但没有 XML，直接用代码构造
class LoveCounter extends StatelessWidget {
  final int days;           // 在一起天数
  final DateTime startDate; // 起始日期

  /// 构造函数
  /// required = 必填参数，不传 IDE 会报错
  const LoveCounter({
    super.key,
    required this.days,
    required this.startDate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      // Container = 万能容器，可以设宽高、边距、背景、圆角
      width: double.infinity, // 填满整行
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      // BoxDecoration = 背景装饰（渐变+圆角）
      // Only: 只给底部两个角加圆角，顶部直角
      decoration: const BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        // Column = 垂直排列，类似 LinearLayout vertical
        children: [
          const Text('💕', style: TextStyle(fontSize: 40)),
          const SizedBox(height: 8),
          const Text(
            '我们在一起',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            '$days',    // $变量名 = 字符串插值，类似 Java 的 "xxx" + days
            style: const TextStyle(
              color: Colors.white,
              fontSize: 56,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            '天',
            style: TextStyle(color: Colors.white70, fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            // padLeft = 补零，如 "7" → "07"
            '${startDate.year}.${startDate.month.toString().padLeft(2, '0')}.${startDate.day.toString().padLeft(2, '0')} 起',
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
