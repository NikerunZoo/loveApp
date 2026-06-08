/// 日志工具 — 统一打印后端调用日志
///
/// 用法: AppLogger.log('[AuthService] sendCode', phone: phone);
///       AppLogger.error('[AuthService] verifyCode', e, {phone: phone});
import 'package:flutter/foundation.dart';

class AppLogger {
  static String _tag = 'LoveApp';

  /// 打印后端调用日志（成功/信息）
  static void log(String message, {Object? result, Map<String, dynamic>? params}) {
    final paramStr = params != null ? ' params=$params' : '';
    final resultStr = result != null ? ' => $result' : '';
    debugPrint('[$_tag] ✅ $message$paramStr$resultStr');
  }

  /// 打印后端调用错误日志
  static void error(String message, Object error, {Map<String, dynamic>? params}) {
    final paramStr = params != null ? ' params=$params' : '';
    debugPrint('[$_tag] ❌ $message$paramStr');
    debugPrint('[$_tag]    Error: $error');
  }

  /// 打印后端调用开始
  static void start(String message, {Map<String, dynamic>? params}) {
    final paramStr = params != null ? ' params=$params' : '';
    debugPrint('[$_tag] ▶️  $message$paramStr');
  }

  /// 打印后端调用结束
  static void end(String message) {
    debugPrint('[$_tag] ⏹️  $message');
  }
}
