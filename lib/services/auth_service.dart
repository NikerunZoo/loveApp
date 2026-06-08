import 'package:love_app/config/leancloud_init.dart';

/// 认证服务 — 手机号验证码登录/注册
///    LeanCloud 的 verifyPhone + signUpOrLoginByMobilePhone
///    相当于 WMS 项目中 APIService 的 executeAuthLogin 方法
///
/// 对比 WMS：不需要 @POST 注解，直接用 async/await 调 HTTP
class AuthService {
  /// 发送短信验证码（LeanCloud 免费 100 条/天）
  static Future<void> requestSMSCode(String phone) async {
    await LeanCloudAPI.post('/1.1/requestSmsCode', {
      'mobilePhoneNumber': phone,
    });
  }

  /// 验证码登录 — 如果手机号未注册，LeanCloud 会自动创建用户
  /// 返回: { sessionToken, objectId, nickname, ... }
  static Future<Map<String, dynamic>> loginWithSMS(
    String phone,
    String code,
  ) async {
    final result = await LeanCloudAPI.post('/1.1/login', {
      'mobilePhoneNumber': phone,
      'smsCode': code,
    });
    return result;
  }

  /// 获取用户信息
  static Future<Map<String, dynamic>> getUserInfo(
    String objectId,
    String sessionToken,
  ) async {
    return await LeanCloudAPI.get(
      '/1.1/users/$objectId',
      extraHeaders: {'X-LC-Session': sessionToken},
    );
  }

  /// 更新用户信息 — 昵称、心情 emoji 等
  /// sessionToken = 登录凭证，LeanCloud 用于验证身份
  /// 对比 WMS: Authorization header 中的 sToken
  static Future<void> updateUser(
    String objectId,
    String sessionToken,
    Map<String, dynamic> data,
  ) async {
    await LeanCloudAPI.put(
      '/1.1/users/$objectId',
      data,
      extraHeaders: {'X-LC-Session': sessionToken},
    );
  }
}
