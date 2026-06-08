import 'package:flutter/material.dart';

/// 全局颜色常量 — 天空蓝配色方案
/// 类似 WMS 项目中的 colors.xml
/// 用法：AppColors.primary → 直接用，不需要 findViewById
class AppColors {
  /// 主色 — 天空蓝 #7EC8E3（按钮、图标、强调文字）
  static const primary = Color(0xFF7EC8E3);
  /// 辅色 — 浅天蓝 #A8D8EA（渐变第二色、次要元素）
  static const secondary = Color(0xFFA8D8EA);
  /// 浅色 — 极浅蓝 #D4EEF5（背景色块、卡片底色）
  static const light = Color(0xFFD4EEF5);
  /// 背景 — 纯白 #FFFFFF
  static const background = Color(0xFFFFFFFF);
  /// 强调 — 粉红 #FF6B8A（爱心、未读红点、删除按钮）
  static const accent = Color(0xFFFF6B8A);
  /// 深色文字 #2D3E4F
  static const textDark = Color(0xFF2D3E4F);
  /// 浅色文字 #8E9AAF（说明文字、时间戳）
  static const textLight = Color(0xFF8E9AAF);

  /// 主渐变 — 从 primary 到 secondary（顶部到底部）
  static const gradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primary, secondary],
  );

  /// 浅渐变 — 从 secondary 到 light（登录页背景等）
  static const gradientLight = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [secondary, light],
  );
}
