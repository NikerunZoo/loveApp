import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:love_app/config/app_colors.dart';
import 'package:love_app/providers/auth_provider.dart';
import 'pair_screen.dart';
import 'home_screen.dart';

/// 登录页 — 手机号 + 验证码
///
/// 对比 WMS 的 LoginActivity:
///   同一个逻辑，但不需要 findViewById + setOnClickListener
///   TextEditingController = EditText.getText()
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // TextEditingController = 输入框控制器，类似 EditText
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  bool _codeSent = false; // 是否已发送验证码（控制输入框显示）

  @override
  void dispose() {
    // 释放资源 — 类似 Android 的 onDestroy
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  /// 发送验证码
  Future<void> _sendCode() async {
    final phone = _phoneController.text.trim();
    if (phone.length != 11) {
      EasyLoading.showError('请输入正确的手机号');
      return;
    }
    try {
      await context.read<AuthProvider>().sendCode(phone);
      setState(() => _codeSent = true);
      EasyLoading.showSuccess('验证码已发送');
    } catch (e) {
      EasyLoading.showError('发送失败: $e');
    }
  }

  /// 登录
  Future<void> _login() async {
    final phone = _phoneController.text.trim();
    final code = _codeController.text.trim();
    if (code.length != 6) {
      EasyLoading.showError('请输入6位验证码');
      return;
    }
    try {
      await context.read<AuthProvider>().login(phone, code);
      final auth = context.read<AuthProvider>();
      // 登录后根据配对状态跳转
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => auth.isPaired ? const HomeScreen() : const PairScreen(),
        ),
      );
    } catch (e) {
      EasyLoading.showError('登录失败: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.gradientLight),
        child: SafeArea(
          // SafeArea = 避开刘海屏/状态栏
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('💕', style: TextStyle(fontSize: 48)),
                  const SizedBox(height: 12),
                  const Text(
                    '属于我们',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 32),
                  // 手机号输入框
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    maxLength: 11,
                    decoration: InputDecoration(
                      hintText: '手机号',
                      prefixIcon: const Icon(Icons.phone_iphone),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // 验证码输入框（发送验证码后才显示）
                  if (_codeSent)
                    TextField(
                      controller: _codeController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: InputDecoration(
                        hintText: '验证码',
                        prefixIcon: const Icon(Icons.lock_outline),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),
                  // 登录按钮
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _codeSent ? _login : _sendCode,
                      child: Text(
                        _codeSent ? '登录' : '获取验证码',
                        style: const TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
