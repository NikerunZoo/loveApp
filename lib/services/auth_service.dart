import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:love_app/utils/app_logger.dart';

/// 认证服务 — Supabase 邮箱 + 密码登录
///
/// 不用验证码，直接注册账号密码（适合私人情侣 App）
/// 需要先在 Supabase 后台关闭「Confirm email」
class AuthService {
  final _auth = Supabase.instance.client.auth;

  /// 注册（带昵称）
  Future<AuthResponse> signUp(String email, String password, {String? nickname}) async {
    AppLogger.start('[AuthService] signUp', params: {'email': email, 'nickname': nickname});
    try {
      final response = await _auth.signUp(
        email: email,
        password: password,
        data: {'nickname': nickname ?? '新用户'},
      );
      AppLogger.log('[AuthService] signUp 成功', result: 'user=${response.user?.id}');
      return response;
    } catch (e) {
      AppLogger.error('[AuthService] signUp', e, params: {'email': email});
      rethrow;
    }
  }

  /// 密码登录
  Future<AuthResponse> login(String email, String password) async {
    AppLogger.start('[AuthService] login', params: {'email': email});
    try {
      final response = await _auth.signInWithPassword(email: email, password: password);
      AppLogger.log('[AuthService] login 成功', result: 'user=${response.user?.id}');
      return response;
    } catch (e) {
      AppLogger.error('[AuthService] login', e, params: {'email': email});
      rethrow;
    }
  }

  /// 获取当前登录用户
  User? get currentUser => _auth.currentUser;

  /// 获取当前 session
  Session? get currentSession => _auth.currentSession;

  /// 是否已登录
  bool get isLoggedIn => _auth.currentUser != null;

  /// 退出登录
  Future<void> signOut() async {
    AppLogger.start('[AuthService] signOut');
    try {
      await _auth.signOut();
      AppLogger.log('[AuthService] signOut 成功');
    } catch (e) {
      AppLogger.error('[AuthService] signOut', e);
      rethrow;
    }
  }
}
