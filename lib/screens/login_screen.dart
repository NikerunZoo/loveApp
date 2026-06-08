import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:love_app/config/app_colors.dart';
import 'package:love_app/providers/auth_provider.dart';
import 'pair_screen.dart';
import 'home_screen.dart';

/// 登录/注册页 — 邮箱 + 密码 + 昵称
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nicknameController = TextEditingController();
  bool _isRegister = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      EasyLoading.showError('请输入正确的邮箱地址');
      return;
    }
    if (password.length < 6) {
      EasyLoading.showError('密码至少6位');
      return;
    }
    if (_isRegister) {
      final nickname = _nicknameController.text.trim();
      if (nickname.isEmpty) {
        EasyLoading.showError('请输入昵称');
        return;
      }
    }

    final auth = context.read<AuthProvider>();
    try {
      if (_isRegister) {
        final nickname = _nicknameController.text.trim();
        await auth.register(email, password, nickname: nickname);
        await auth.login(email, password);
      } else {
        await auth.login(email, password);
      }
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              auth.isPaired ? const HomeScreen() : const PairScreen(),
        ),
      );
    } catch (e) {
      final msg = e.toString().contains('Invalid login credentials')
          ? '邮箱或密码错误'
          : e.toString().contains('already registered')
              ? '该邮箱已注册，请直接登录'
              : e.toString().contains('weak_password')
                  ? '密码太弱，至少6位'
                  : '操作失败: ${e.toString().split('Exception: ').last}';
      EasyLoading.showError(msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.gradientLight),
        child: SafeArea(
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
                  // 昵称输入框（注册模式才显示）
                  if (_isRegister) ...[
                    TextField(
                      controller: _nicknameController,
                      decoration: InputDecoration(
                        hintText: '昵称（如：宝贝）',
                        prefixIcon: const Icon(Icons.person_outline),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  // 邮箱输入框
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: '邮箱',
                      prefixIcon: const Icon(Icons.email_outlined),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // 密码输入框
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      hintText: '密码（至少6位）',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: AppColors.textLight,
                        ),
                        onPressed: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // 登录/注册按钮
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: Text(
                        _isRegister ? '注册' : '登录',
                        style:
                            const TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // 切换登录/注册
                  TextButton(
                    onPressed: () => setState(() => _isRegister = !_isRegister),
                    child: Text(
                      _isRegister ? '已有账号？去登录' : '没有账号？去注册',
                      style:
                          const TextStyle(color: AppColors.primary, fontSize: 14),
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
