import 'package:flutter/material.dart';

/// 纸条状态管理 — 收件箱、发件箱、未读数
/// 当前为临时存根 (stub)，完整实现在 Task 5
class NoteProvider extends ChangeNotifier {
  /// 未读纸条数量 — getter 只读属性
  int get unreadCount => 0;
}
