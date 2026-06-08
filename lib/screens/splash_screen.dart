import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:love_app/config/app_colors.dart';
import 'package:love_app/providers/auth_provider.dart';
import 'login_screen.dart';
import 'home_screen.dart';

/// 启动页 — App 打开后的第一个画面，2秒后自动跳转
///
/// StatefulWidget = 有状态的 Widget（需要计时器变化）
/// 对比 WMS: 类似 Activity with Handler.postDelayed()
///
/// 为什么是 StatefulWidget？
///   因为需要 initState() 启动定时器
///   StatelessWidget 没有 initState()
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // 等待 Session 恢复，然后跳转
    _navigateAfterSessionCheck();
  }

  Future<void> _navigateAfterSessionCheck() async {
    // Supabase 的 initialSession 已经是同步的（初始化时 await 过了），
    // 这里额外等一帧确保 Provider 构建完成
    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;

    final auth = context.read<AuthProvider>();
    if (!mounted) return;

    final destination = auth.isLoggedIn ? const HomeScreen() : const LoginScreen();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.gradient),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('💕', style: TextStyle(fontSize: 64)),
            SizedBox(height: 16),
            Text(
              '属于我们',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '两个人的小世界',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
