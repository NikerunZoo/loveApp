import 'package:flutter/material.dart';
import 'package:love_app/models/love_user.dart';
import 'package:love_app/models/couple.dart';
import 'package:love_app/services/auth_service.dart';
import 'package:love_app/services/couple_service.dart';

/// 认证状态管理 — 整个 App 最核心的 Provider
///
/// 职责: 登录、配对、用户信息、对方状态
/// 对比 WMS: 这相当于 Presenter + Model 的合体
///
/// 使用方式:
///   // 任何 Widget 中获取:
///   final auth = context.watch<AuthProvider>();
///   // 监听状态变化，auth 数据变了 → UI 自动重建
///
/// ChangeNotifier 原理:
///   1. 修改内部变量
///   2. 调用 notifyListeners()
///   3. Flutter 自动重新执行所有 watch<AuthProvider>() 的 Widget 的 build()
///   4. 不需要手动 setText()、notifyDataSetChanged()
class AuthProvider extends ChangeNotifier {
  // ===== 私有变量（_ 前缀 = 只能在本文件内访问）=====
  LoveUser? _currentUser;   // ? = 可能为空（未登录）
  Couple? _couple;          // 情侣关系（未配对为空）
  String? _sessionToken;    // LeanCloud 登录凭证
  bool _isLoading = false;  // 是否正在加载

  // ===== 公开 getter（外界访问用，不允许直接修改内部变量）=====
  LoveUser? get currentUser => _currentUser;
  Couple? get couple => _couple;
  String? get sessionToken => _sessionToken;
  bool get isLoading => _isLoading;

  /// 是否已登录 — 有用户且 token 不为空
  bool get isLoggedIn => _currentUser != null && _sessionToken != null;

  /// 是否已配对 — 有情侣关系
  bool get isPaired => _couple != null;

  // ===== 认证方法 =====

  /// 发送验证码
  Future<void> sendCode(String phone) async {
    _isLoading = true;
    notifyListeners(); // UI 显示 loading
    try {
      await AuthService.requestSMSCode(phone);
    } finally {
      // finally 保证无论成功失败，都隐藏 loading
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 验证码登录
  Future<void> login(String phone, String code) async {
    _isLoading = true;
    notifyListeners();
    try {
      // 1. LeanCloud 登录（自动注册新用户）
      final result = await AuthService.loginWithSMS(phone, code);
      _sessionToken = result['sessionToken'];
      _currentUser = LoveUser.fromJson({
        ...result,                                   // 展开 LeanCloud 返回的所有字段
        'sessionToken': result['sessionToken'],      // 额外保存 sessionToken
      });

      // 2. 如果用户已有 coupleId，加载情侣关系
      if (result['coupleId'] != null) {
        final c = await CoupleService.getCouple(
          coupleId: result['coupleId'],
          sessionToken: _sessionToken!,
        );
        _couple = Couple.fromJson(c);
      }
    } finally {
      _isLoading = false;
      notifyListeners(); // 通知 UI: 登录完成，重新渲染
    }
  }

  // ===== 配对方法 =====

  /// 创建配对 — 生成6位码
  Future<String> createPair(String startDate) async {
    final result = await CoupleService.createCouple(
      userId: _currentUser!.objectId,
      sessionToken: _sessionToken!,
      startDate: startDate,
    );
    // 更新用户的 coupleId
    _currentUser = LoveUser.fromJson({
      ..._currentUser!.toJson(),
      'coupleId': result['objectId'],
    });
    // 重新加载完整的 Couple 数据
    final c = await CoupleService.getCouple(
      coupleId: result['objectId'],
      sessionToken: _sessionToken!,
    );
    _couple = Couple.fromJson(c);
    notifyListeners();
    return result['pairCode']; // 返回6位配对码用于显示
  }

  /// 加入配对 — 输入6位码
  Future<void> joinPair(String code) async {
    await CoupleService.joinByCode(
      code: code,
      userId: _currentUser!.objectId,
      sessionToken: _sessionToken!,
    );
    // 重新获取用户信息（包含新的 coupleId）
    final userInfo = await AuthService.getUserInfo(
      _currentUser!.objectId,
      _sessionToken!,
    );
    _currentUser = LoveUser.fromJson({
      ...userInfo,
      'sessionToken': _sessionToken!,
    });
    // 加载情侣关系
    if (_currentUser!.coupleId != null) {
      final c = await CoupleService.getCouple(
        coupleId: _currentUser!.coupleId!,
        sessionToken: _sessionToken!,
      );
      _couple = Couple.fromJson(c);
    }
    notifyListeners();
  }

  // ===== 用户操作 =====

  /// 更新心情 emoji
  Future<void> updateMood(String emoji) async {
    _currentUser = LoveUser.fromJson({
      ..._currentUser!.toJson(),
      'moodEmoji': emoji,
    });
    notifyListeners(); // 先本地更新 UI（乐观更新）
    // 再同步到服务器
    await AuthService.updateUser(
      _currentUser!.objectId,
      _sessionToken!,
      {'moodEmoji': emoji},
    );
  }

  // ===== 对方信息 =====

  /// 对方的今日心情 — 用于首页显示
  String? get partnerMood {
    if (_couple == null) return null;
    // 判断当前用户是 user1 还是 user2，返回另一方的 mood
    if (_couple!.user1?.objectId == _currentUser?.objectId) {
      return _couple!.user2?.moodEmoji;
    }
    return _couple!.user1?.moodEmoji;
  }

  /// 对方昵称 — 用于首页 "TA" 的显示
  String? get partnerName {
    if (_couple == null) return null;
    if (_couple!.user1?.objectId == _currentUser?.objectId) {
      return _couple!.user2?.nickname ?? 'TA';
    }
    return _couple!.user1?.nickname ?? 'TA';
  }
}
