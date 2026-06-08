import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:love_app/models/love_user.dart';
import 'package:love_app/models/couple.dart';
import 'package:love_app/services/auth_service.dart';
import 'package:love_app/services/couple_service.dart';

/// 认证状态管理 — Supabase 版本
///
/// 对比 LeanCloud 版本：
///   之前: 管理 sessionToken、手调 REST API
///   现在: Supabase SDK 自动管理 Session，User 对象直接可用
class AuthProvider extends ChangeNotifier {
  final _authService = AuthService();
  final _coupleService = CoupleService();

  LoveUser? _currentUser;
  Couple? _couple;
  bool _isLoading = false;

  LoveUser? get currentUser => _currentUser;
  Couple? get couple => _couple;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _authService.isLoggedIn;
  bool get isPaired => _couple != null;

  /// 发送验证码
  Future<void> sendCode(String phone) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.sendCode(phone);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 验证码登录
  Future<void> login(String phone, String code) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _authService.verifyCode(phone, code);
      final user = response.user;
      if (user == null) throw Exception('登录失败');

      _currentUser = LoveUser.fromSupabase(user);
      // 检查是否已有配对关系
      final coupleId = await _coupleService.getMyCoupleId(user.id);
      if (coupleId != null) {
        final c = await _coupleService.getCouple(coupleId);
        if (c != null) _couple = Couple.fromSupabase(c);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 创建配对
  Future<String> createPair(String startDate) async {
    final user = _authService.currentUser!;
    final result = await _coupleService.createCouple(
      userId: user.id,
      startDate: startDate,
    );
    // 重新加载 Couple
    final coupleId = result['id'].toString();
    final c = await _coupleService.getCouple(coupleId);
    if (c != null) _couple = Couple.fromSupabase(c);
    notifyListeners();
    return result['pairCode'].toString();
  }

  /// 加入配对
  Future<void> joinPair(String code) async {
    final user = _authService.currentUser!;
    await _coupleService.joinByCode(code: code, userId: user.id);
    final coupleId = await _coupleService.getMyCoupleId(user.id);
    if (coupleId != null) {
      final c = await _coupleService.getCouple(coupleId);
      if (c != null) _couple = Couple.fromSupabase(c);
    }
    notifyListeners();
  }

  /// 更新心情
  Future<void> updateMood(String emoji) async {
    final user = _authService.currentUser!;
    _currentUser = LoveUser.fromSupabase(user, moodEmoji: emoji);
    notifyListeners();
    // Supabase 更新 profile
    await Supabase.instance.client
        .from('profiles')
        .update({'mood_emoji': emoji}).eq('id', user.id);
  }

  /// 对方心情
  String? get partnerMood {
    if (_couple == null) return null;
    if (_couple!.user1?.id == _currentUser?.id) return _couple!.user2?.moodEmoji;
    return _couple!.user1?.moodEmoji;
  }

  /// 对方昵称
  String? get partnerName {
    if (_couple == null) return null;
    if (_couple!.user1?.id == _currentUser?.id) {
      return _couple!.user2?.nickname ?? 'TA';
    }
    return _couple!.user1?.nickname ?? 'TA';
  }
}
