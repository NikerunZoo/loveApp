import 'package:flutter/material.dart';
import 'package:love_app/config/app_colors.dart';

/// 渐变按钮 — 天空蓝渐变背景的通用按钮
///
/// 用法:
///   GradientButton(text: '登录', icon: Icons.login, onPressed: () => ...)
///   GradientButton(text: '创建配对', fullWidth: true)
class GradientButton extends StatelessWidget {
  final String text;         // 按钮文字
  final IconData? icon;      // 可选图标
  final VoidCallback? onPressed;
  final bool fullWidth;      // 是否填满整行

  const GradientButton({
    super.key,
    required this.text,
    this.icon,
    this.onPressed,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    // Ink = 不可滚动的 Material 子类，配合 InkWell 实现水波纹
    final child = Ink(
      decoration: BoxDecoration(
        gradient: AppColors.gradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        constraints: fullWidth
            ? const BoxConstraints(minWidth: double.infinity)
            : null,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
    // Material 嵌套 InkWell = 可点击的水波纹按钮
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: child,
      ),
    );
  }
}
