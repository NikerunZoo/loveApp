import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:love_app/config/app_colors.dart';
import 'package:love_app/providers/auth_provider.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'scan_screen.dart';

/// 配对页面 — 创建配对码/二维码 + 输入码加入
///
/// TabBar + TabBarView = 类似 Android 的 ViewPager + TabLayout
/// 两个 Tab: "创建配对"（你） 和 "加入配对"（她）
class PairScreen extends StatefulWidget {
  const PairScreen({super.key});

  @override
  State<PairScreen> createState() => _PairScreenState();
}

class _PairScreenState extends State<PairScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _pairCode;
  final _codeController = TextEditingController();
  bool _isCreating = false;
  DateTime _startDate = DateTime.now(); // 默认今天，用户可以改

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  /// 创建配对
  Future<void> _createPair() async {
    setState(() => _isCreating = true);
    try {
      final dateStr = '${_startDate.year}-${_startDate.month.toString().padLeft(2, '0')}-${_startDate.day.toString().padLeft(2, '0')}';
      final code = await context
          .read<AuthProvider>()
          .createPair(dateStr);
      setState(() => _pairCode = code);
    } catch (e) {
      EasyLoading.showError('创建失败: $e');
    }
    setState(() => _isCreating = false);
  }

  /// 选择纪念日
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      helpText: '选择你们在一起的日子',
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  /// 加入配对
  Future<void> _joinPair() async {
    final code = _codeController.text.trim();
    if (code.length != 6) {
      EasyLoading.showError('请输入6位配对码');
      return;
    }
    try {
      await context.read<AuthProvider>().joinPair(code);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      EasyLoading.showError('加入失败: $e');
    }
  }

  /// 扫码加入
  Future<void> _scanQrCode() async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const ScanScreen()),
    );
    if (code != null && code.length == 6) {
      _codeController.text = code;
      // 自动加入
      await _joinPair();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('配对'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, size: 20),
            tooltip: '退出登录',
            onPressed: () async {
              await context.read<AuthProvider>().signOut();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Tab 切换条
          Container(
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.light,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textLight,
              tabs: const [Tab(text: '创建配对'), Tab(text: '加入配对')],
            ),
          ),
          // Tab 内容区
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildCreateTab(), _buildJoinTab()],
            ),
          ),
        ],
      ),
    );
  }

  // ===== "创建配对" Tab =====
  Widget _buildCreateTab() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (_pairCode != null) ...[
            // 已生成配对码 → 显示大号数字 + 二维码
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: AppColors.gradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text('你的配对码',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 16),
                  Text(
                    _pairCode!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 8, // 数字间距
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('3 分钟内有效',
                      style: TextStyle(color: Colors.white54, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // 二维码 — qr_flutter 插件
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrImageView(
                data: _pairCode!,
                version: QrVersions.auto,
                size: 160,
              ),
            ),
            const SizedBox(height: 12),
            Text('让对方扫这个二维码',
                style: TextStyle(color: Colors.grey[500], fontSize: 13)),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _pairCode!));
                EasyLoading.showSuccess('已复制');
              },
              icon: const Icon(Icons.copy),
              label: const Text('复制配对码'),
            ),
          ] else ...[
            // 未生成 → 选日期 + 创建按钮
            const Text('📱', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            const Text('创建一个情侣配对',
                style: TextStyle(fontSize: 18, color: AppColors.textDark)),
            const SizedBox(height: 8),
            const Text('生成配对码后，让她扫码加入',
                style: TextStyle(fontSize: 13, color: AppColors.textLight)),
            const SizedBox(height: 20),
            // 日期选择
            InkWell(
              onTap: _pickDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.calendar_today, size: 18, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(
                      '${_startDate.year}.${_startDate.month.toString().padLeft(2, '0')}.${_startDate.day.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontSize: 16, color: AppColors.textDark),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isCreating ? null : _createPair,
              child: Text(_isCreating ? '创建中...' : '创建配对'),
            ),
          ],
        ],
      ),
    );
  }

  // ===== "加入配对" Tab =====
  Widget _buildJoinTab() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📱', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          const Text('加入她的配对',
              style: TextStyle(fontSize: 18, color: AppColors.textDark)),
          const SizedBox(height: 8),
          const Text('输入她给你的 6 位配对码',
              style: TextStyle(fontSize: 13, color: AppColors.textLight)),
          const SizedBox(height: 24),
          TextField(
            controller: _codeController,
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 32, letterSpacing: 12),
            decoration: InputDecoration(
              hintText: '000 000',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _joinPair,
              child: const Text('加入配对'),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _scanQrCode,
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('扫码加入'),
          ),
        ],
      ),
    );
  }
}
