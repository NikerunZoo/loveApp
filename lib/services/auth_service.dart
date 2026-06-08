import 'package:supabase_flutter/supabase_flutter.dart';

/// 认证服务 — Supabase 手机验证码登录
///
/// 对比之前的 LeanCloud:
///   之前: 手写 HTTP POST /1.1/login + Header + jsonDecode
///   现在: supabase.auth.signInWithOtp(phone: xxx) 一行搞定！
///
/// Supabase 的 Auth 模块自带:
///   - 短信验证码发送
///   - 自动注册新用户
///   - Session 管理（token 自动存储/刷新）
///   - 用户信息查询
class AuthService {
  final _auth = Supabase.instance.client.auth;

  /// 发送短信验证码 — Supabase 自带，国内手机号+86前缀
  Future<void> sendCode(String phone) async {
    await _auth.signInWithOtp(phone: '+86$phone');
  }

  /// 验证码登录 — 验证 OTP 并登录
  /// 返回的 session 包含 access_token、user 等信息
  Future<AuthResponse> verifyCode(String phone, String code) async {
    return await _auth.verifyOTP(
      phone: '+86$phone',
      token: code,
      type: OtpType.sms,
    );
  }

  /// 获取当前登录用户
  User? get currentUser => _auth.currentUser;

  /// 获取当前 session
  Session? get currentSession => _auth.currentSession;

  /// 是否已登录
  bool get isLoggedIn => _auth.currentUser != null;

  /// 退出登录
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
