import 'package:flutter/material.dart';
import 'package:love_app/models/couple.dart';
import 'package:love_app/services/quote_service.dart';

/// 首页数据状态 — 恋爱天数 + 每日情话
///
/// 使用方式:
///   final home = context.watch<HomeProvider>();
///   Text('${home.daysTogether}'); // 天数自动更新
///   Text(home.dailyQuote);         // 情话
class HomeProvider extends ChangeNotifier {
  String _dailyQuote = '';     // 今日情话
  int _daysTogether = 0;       // 在一起天数
  DateTime? _startDate;        // 起始日期

  // ===== getter =====
  String get dailyQuote => _dailyQuote;
  int get daysTogether => _daysTogether;
  DateTime? get startDate => _startDate;

  /// 初始化 — 配对成功后调用
  /// couple.startDate = 你们在一起的日期 "2025-07-20"
  void init(Couple couple) {
    _startDate = couple.startDate;
    _daysTogether = couple.daysTogether;
    _dailyQuote = QuoteService.getRandom();
    notifyListeners(); // 通知 UI: 首页数据就绪
  }

  /// 换一条情话 — 用户点击刷新按钮
  void refreshQuote() {
    _dailyQuote = QuoteService.getRandom();
    notifyListeners();
  }
}
