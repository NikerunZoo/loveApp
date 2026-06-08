import 'package:flutter/material.dart';

/// 认证状态管理 — 控制登录、配对、用户信息
/// ChangeNotifier = 可监听的变化源，类似 WMS 项目中的 BasePresenter
/// 当内部数据改变时调用 notifyListeners()，UI 自动刷新
///
/// 对比 WMS 的 MVP:
///   AuthProvider（Flutter）= Presenter（Android）
///   notifyListeners()        = view.onSuccess() + 手动 setText()
///
/// 当前为临时存根 (stub)，完整实现在 Task 4
class AuthProvider extends ChangeNotifier {
  /// 是否已登录 — Dart 的 getter，直接访问: auth.isLoggedIn
  bool get isLoggedIn => false;
  /// 是否已配对 — => 是 return 的简写
  bool get isPaired => false;
}
