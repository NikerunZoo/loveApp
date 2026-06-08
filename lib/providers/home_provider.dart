import 'package:flutter/material.dart';

/// 首页数据状态 — 恋爱天数、每日情话
/// 当前为临时存根 (stub)，完整实现在 Task 6
class HomeProvider extends ChangeNotifier {
  /// 每日情话 — Dart 中 String 默认就是可空类型，不需要写 String?
  String dailyQuote = '';
  /// 恋爱天数 — int 相当于 Java 的 int（但 Dart 中一切都是对象）
  int daysTogether = 0;
}
