import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:love_app/config/app_colors.dart';
import 'package:love_app/providers/auth_provider.dart';
import 'package:love_app/providers/home_provider.dart';
import 'package:love_app/providers/note_provider.dart';
import 'package:love_app/widgets/love_counter.dart';
import 'package:love_app/widgets/mood_selector.dart';
import 'login_screen.dart';
import 'album_screen.dart';
import 'diary_screen.dart';
import 'note_list_screen.dart';
import 'note_compose_screen.dart';
import 'anniversary_screen.dart';

/// 首页 — 沉浸式布局，恋爱计时器 + 快捷信息 + 情话 + 功能入口
///
/// 对比 WMS: 这是 MainActivity 的 Flutter 版本
///   context.watch<T>() = 监听 Provider 变化，类似 Presenter.onSuccess() 触发 UI 刷新
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_disposed) return;
      final auth = context.read<AuthProvider>();
      final home = context.read<HomeProvider>();
      final note = context.read<NoteProvider>();

      // 等待 session 恢复完成
      await auth.restoreSession();
      if (_disposed) return;

      if (auth.couple != null) {
        home.init(auth.couple!);
      }
      final userId = auth.currentUser?.id;
      if (auth.isLoggedIn && userId != null) {
        note.loadNotes(userId);
      }
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // watch = 监听变化，Provider 数据变了就重新 build
    final auth = context.watch<AuthProvider>();
    final home = context.watch<HomeProvider>();
    final note = context.watch<NoteProvider>();

    return Scaffold(
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              // 用户信息头部
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(gradient: AppColors.gradient),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.white,
                      child: Text(
                        auth.currentUser?.nickname?.isNotEmpty == true
                            ? auth.currentUser!.nickname![0]
                            : '💕',
                        style: const TextStyle(fontSize: 28),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      auth.currentUser?.nickname ?? '未设置昵称',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      auth.email ?? '',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
              // 配对信息
              if (auth.couple != null) ...[
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.favorite, color: AppColors.accent, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        '与 ${auth.partnerName ?? 'TA'} 配对中',
                        style: const TextStyle(fontSize: 14, color: AppColors.textDark),
                      ),
                    ],
                  ),
                ),
                const Divider(),
              ],
              // 编辑昵称
              ListTile(
                leading: const Icon(Icons.edit, color: AppColors.primary),
                title: const Text('修改昵称'),
                onTap: () {
                  Navigator.pop(context);
                  _showEditNickname(context);
                },
              ),
              const Spacer(),
              // 退出登录
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: AppColors.accent),
                title: const Text('退出登录', style: TextStyle(color: AppColors.accent)),
                onTap: () async {
                  // 关闭 Drawer
                  Navigator.pop(context);
                  // 确认对话框
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('退出登录'),
                      content: const Text('确定要退出登录吗？'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('取消'),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
                          child: const Text('退出', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await context.read<AuthProvider>().signOut();
                    if (!context.mounted) return;
                    // 跳转到登录页
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (route) => false,
                    );
                  }
                },
              ),
              const SizedBox(height: 16),
              // 版本信息
              Text(
                'LoveApp v1.0.0',
                style: TextStyle(fontSize: 12, color: Colors.grey[400]),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ===== 恋爱计时器 =====
              LoveCounter(
                days: home.daysTogether,
                startDate: home.startDate ?? DateTime(2025, 7, 20),
              ),
              const SizedBox(height: 16),

              // ===== 三列快捷信息 =====
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildInfoChip('🎂', '${_nextAnniversaryDays(home.startDate)}天', '纪念日'),
                    const SizedBox(width: 12),
                    _buildInfoChip('💝', auth.partnerName ?? 'TA', '对方'),
                    const SizedBox(width: 12),
                    _buildInfoChip(auth.partnerMood ?? '😊', '心情', '对方心情'),
                  ],
                ),
              ),

              // ===== 今日心情 =====
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.light,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('今天心情怎么样？',
                          style: TextStyle(fontSize: 13, color: AppColors.textLight)),
                      const SizedBox(height: 8),
                      MoodSelector(
                        selected: auth.currentUser?.moodEmoji,
                        onSelected: (emoji) => auth.updateMood(emoji),
                      ),
                    ],
                  ),
                ),
              ),

              // ===== 每日情话 =====
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.light.withOpacity(0.5),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Text('💬', style: TextStyle(fontSize: 16)),
                          const SizedBox(width: 8),
                          const Text('每日情话',
                              style: TextStyle(color: AppColors.textLight, fontSize: 13)),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => home.refreshQuote(),
                            child: const Icon(Icons.refresh, size: 18, color: AppColors.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        home.dailyQuote,
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.textDark,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ===== 功能入口 2×2 网格 =====
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.8,
                  children: [
                    _buildNavCard(
                      '📝', '恋爱日记', '记录甜蜜日常',
                      () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const DiaryScreen())),
                    ),
                    _buildNavCard(
                      '💌',
                      '小纸条',
                      note.unreadCount > 0 ? '未读 ${note.unreadCount}' : '收发纸条',
                      () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const NoteListScreen())),
                    ),
                    _buildNavCard(
                      '📸', '回忆墙', '我们的照片',
                      () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const AlbumScreen())),
                    ),
                    _buildNavCard(
                      '⏰',
                      '纪念日',
                      '重要日子提醒',
                      () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const AnniversaryScreen())),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),

      // FAB — 快速写纸条
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NoteComposeScreen()),
        ),
        backgroundColor: AppColors.accent,
        child: const Icon(Icons.edit, color: Colors.white),
      ),
    );
  }

  /// 小信息卡片（纪念日/对方/心情）
  Widget _buildInfoChip(String emoji, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.light.withOpacity(0.4),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 2),
            Text(value,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textDark)),
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
          ],
        ),
      ),
    );
  }

  /// 功能入口卡片
  Widget _buildNavCard(String emoji, String title, String subtitle, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColors.light.withOpacity(0.4),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textDark)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textLight, size: 20),
          ],
        ),
      ),
    );
  }

  /// 弹出修改昵称对话框
  void _showEditNickname(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final controller = TextEditingController(text: auth.currentUser?.nickname ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('修改昵称'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: '输入新昵称',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
          ElevatedButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              try {
                await auth.updateNickname(name);
                Navigator.pop(ctx);
              } catch (_) {
                // 已通过日志记录
              }
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  /// 计算距离下一个周年纪念日的天数
  int _nextAnniversaryDays(DateTime? start) {
    if (start == null) return 0;
    final now = DateTime.now();
    var next = DateTime(now.year, start.month, start.day);
    if (next.isBefore(now)) {
      next = DateTime(now.year + 1, start.month, start.day);
    }
    return next.difference(now).inDays;
  }
}
