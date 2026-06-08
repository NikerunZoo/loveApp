import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:love_app/models/love_user.dart';
import 'package:love_app/models/couple.dart';
import 'package:love_app/services/auth_service.dart';
import 'package:love_app/services/couple_service.dart';
import 'package:love_app/utils/app_logger.dart';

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
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  LoveUser? get currentUser {
    if (_currentUser != null) return _currentUser;
    return null;
  }

  /// 恢复 Session — 返回 true 表示有 session 且已就绪
  Future<bool> restoreSession() async {
    if (_currentUser != null) return true;
    final user = _authService.currentUser;
    if (user == null) return false;
    try {
      _currentUser = await _loadUserProfile(user);

      // 同时恢复配对关系
      if (_couple == null) {
        final coupleId = await _coupleService.getMyCoupleId(user.id);
        if (coupleId != null) {
          final c = await _coupleService.getCouple(coupleId);
          if (c != null) _couple = Couple.fromSupabase(c);
        }
      }

      notifyListeners();
      return true;
    } catch (_) {
      _currentUser = LoveUser.fromSupabase(user);
      notifyListeners();
      return true;
    }
  }

  Couple? get couple => _couple;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _authService.isLoggedIn;
  bool get isPaired => _couple != null;

  /// 注册（带昵称）
  Future<void> register(String email, String password, {String? nickname}) async {
    AppLogger.start('[AuthProvider] register', params: {'email': email});
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _authService.signUp(email, password, nickname: nickname);
      final user = response.user;
      if (user == null) throw Exception('注册失败');
      _currentUser = LoveUser.fromSupabase(user);
      // 同步写入 profiles 表
      if (nickname != null && nickname.isNotEmpty) {
        await Supabase.instance.client
            .from('profiles')
            .update({'nickname': nickname}).eq('id', user.id);
      }
      AppLogger.log('[AuthProvider] register 注册成功', result: 'userId=${user.id}');
    } catch (e) {
      AppLogger.error('[AuthProvider] register', e, params: {'email': email});
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 密码登录
  Future<void> login(String email, String password) async {
    AppLogger.start('[AuthProvider] login', params: {'email': email});
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _authService.login(email, password);
      final user = response.user;
      if (user == null) throw Exception('登录失败：服务器未返回用户信息');

      // 从 profiles 表读取最新用户信息（昵称、心情）
      _currentUser = await _loadUserProfile(user);
      AppLogger.log('[AuthProvider] login 用户信息就绪', result: 'userId=${user.id}');

      // 检查是否已有配对关系
      final coupleId = await _coupleService.getMyCoupleId(user.id);
      if (coupleId != null) {
        final c = await _coupleService.getCouple(coupleId);
        if (c != null) {
          _couple = Couple.fromSupabase(c);
          AppLogger.log('[AuthProvider] login 恢复配对关系', result: 'coupleId=$coupleId');
        }
      } else {
        AppLogger.log('[AuthProvider] login 无配对关系');
      }
    } catch (e) {
      AppLogger.error('[AuthProvider] login', e, params: {'email': email});
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 创建配对
  Future<String> createPair(String startDate) async {
    AppLogger.start('[AuthProvider] createPair', params: {'startDate': startDate});
    final user = _authService.currentUser;
    if (user == null) throw Exception('请先登录');
    // 如果已经有配对，不能再创建
    if (_couple != null) throw Exception('你们已经配对过了');
    try {
      final result = await _coupleService.createCouple(
        userId: user.id,
        startDate: startDate,
      );
      final coupleId = result['id'].toString();
      final c = await _coupleService.getCouple(coupleId);
      if (c != null) _couple = Couple.fromSupabase(c);
      notifyListeners();
      final pairCode = result['pairCode'].toString();
      AppLogger.log('[AuthProvider] createPair 创建成功', result: 'pairCode=$pairCode');
      return pairCode;
    } catch (e) {
      AppLogger.error('[AuthProvider] createPair', e, params: {'startDate': startDate});
      rethrow;
    }
  }

  /// 加入配对
  Future<void> joinPair(String code) async {
    AppLogger.start('[AuthProvider] joinPair', params: {'code': code});
    final user = _authService.currentUser;
    if (user == null) throw Exception('请先登录');
    if (_couple != null) throw Exception('你们已经配对过了');
    try {
      await _coupleService.joinByCode(code: code, userId: user.id);
      final coupleId = await _coupleService.getMyCoupleId(user.id);
      if (coupleId != null) {
        final c = await _coupleService.getCouple(coupleId);
        if (c != null) {
          _couple = Couple.fromSupabase(c);
          AppLogger.log('[AuthProvider] joinPair 加入成功', result: 'coupleId=$coupleId');
        }
      }
      notifyListeners();
    } catch (e) {
      AppLogger.error('[AuthProvider] joinPair', e, params: {'code': code});
      rethrow;
    }
  }

  /// 更新心情
  Future<void> updateMood(String emoji) async {
    AppLogger.start('[AuthProvider] updateMood', params: {'emoji': emoji});
    final user = _authService.currentUser;
    if (user == null) {
      AppLogger.log('[AuthProvider] updateMood 用户未登录，跳过');
      return;
    }
    _currentUser = LoveUser.fromSupabase(user, moodEmoji: emoji);
    notifyListeners();
    try {
      await Supabase.instance.client
          .from('profiles')
          .update({'mood_emoji': emoji}).eq('id', user.id);
      AppLogger.log('[AuthProvider] updateMood 更新成功');
    } catch (e) {
      AppLogger.error('[AuthProvider] updateMood', e, params: {'emoji': emoji});
    }
  }

  /// 修改昵称
  Future<void> updateNickname(String newNickname) async {
    AppLogger.start('[AuthProvider] updateNickname', params: {'nickname': newNickname});
    final user = _authService.currentUser;
    if (user == null) return;
    try {
      // 更新 profiles 表
      await Supabase.instance.client
          .from('profiles')
          .update({'nickname': newNickname}).eq('id', user.id);
      // 更新本地状态
      _currentUser = LoveUser.fromSupabase(user, nickname: newNickname, moodEmoji: _currentUser?.moodEmoji);
      notifyListeners();
      AppLogger.log('[AuthProvider] updateNickname 成功');
    } catch (e) {
      AppLogger.error('[AuthProvider] updateNickname', e);
      rethrow;
    }
  }

  /// 从 profiles 表加载用户信息（昵称、心情等）
  Future<LoveUser> _loadUserProfile(User user) async {
    try {
      final result = await Supabase.instance.client
          .from('profiles')
          .select('nickname, mood_emoji')
          .eq('id', user.id)
          .single();
      return LoveUser.fromSupabase(user,
          nickname: result['nickname']?.toString(),
          moodEmoji: result['mood_emoji']?.toString());
    } catch (_) {
      // fallback: 从 auth metadata 读
      return LoveUser.fromSupabase(user);
    }
  }

  /// 当前用户邮箱
  String? get email => _authService.currentUser?.email;

  /// 更新纪念日（在一起的日期）
  Future<void> updateStartDate(DateTime newDate) async {
    AppLogger.start('[AuthProvider] updateStartDate', params: {'newDate': newDate.toIso8601String()});
    if (_couple == null) return;
    try {
      final dateStr = '${newDate.year}-${newDate.month.toString().padLeft(2, '0')}-${newDate.day.toString().padLeft(2, '0')}';
      await _coupleService.updateStartDate(_couple!.id, dateStr);
      // 更新本地状态
      _couple = Couple(
        id: _couple!.id,
        startDate: newDate,
        user1: _couple!.user1,
        user2: _couple!.user2,
      );
      notifyListeners();
      AppLogger.log('[AuthProvider] updateStartDate 完成');
    } catch (e) {
      AppLogger.error('[AuthProvider] updateStartDate', e);
      rethrow;
    }
  }

  /// 退出登录 — 清除状态，下次启动回到登录页
  Future<void> signOut() async {
    AppLogger.start('[AuthProvider] signOut');
    try {
      await _authService.signOut();
    } catch (e) {
      AppLogger.error('[AuthProvider] signOut', e);
    } finally {
      // 无论 API 成功与否，清除本地状态
      _currentUser = null;
      _couple = null;
      notifyListeners();
    }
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
