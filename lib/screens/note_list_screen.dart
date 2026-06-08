import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:love_app/providers/auth_provider.dart';
import 'package:love_app/models/love_note.dart';
import 'package:love_app/providers/note_provider.dart';
import 'package:love_app/widgets/note_card.dart';
import 'note_compose_screen.dart';

/// 纸条列表 — 收件箱/发件箱/收藏 三 Tab
///
/// TabBar 类似 Android 的 TabLayout
/// ListView.builder = 高性能列表，只渲染可见项（类似 RecyclerView）
class NoteListScreen extends StatefulWidget {
  const NoteListScreen({super.key});

  @override
  State<NoteListScreen> createState() => _NoteListScreenState();
}

class _NoteListScreenState extends State<NoteListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // 每次进入页面刷新纸条列表
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final userId = auth.currentUser?.id;
      if (userId != null) {
        context.read<NoteProvider>().loadNotes(userId);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final noteProvider = context.watch<NoteProvider>();
    final auth = context.read<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('小纸条'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const NoteComposeScreen())),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(text: '收件箱${noteProvider.unreadCount > 0 ? ' (${noteProvider.unreadCount})' : ''}'),
            const Tab(text: '发出的'),
            const Tab(text: '⭐ 收藏'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 收件箱
          _buildList(noteProvider.received, auth, noteProvider, false),
          // 发出的
          _buildList(noteProvider.sent, auth, noteProvider, true),
          // 收藏（混合列表，每条笔记单独判断方向）
          _buildList(noteProvider.starred, auth, noteProvider, null),
        ],
      ),
    );
  }

  Widget _buildList(
      List<LoveNote> notes, AuthProvider auth, NoteProvider noteProvider, bool? fixedIsSent) {
    final currentUserId = auth.currentUser?.id;
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        // fixedIsSent 为 null 时（收藏Tab混合列表），根据每条笔记的 fromUserId 判断方向
        final isSent = fixedIsSent ??
            (currentUserId != null && note.fromUserId == currentUserId);
        return NoteCard(
          note: note,
          isSent: isSent,
          onTap: () => noteProvider.markAsRead(note),
          onStar: () => noteProvider.toggleStar(note),
        );
      },
    );
  }
}
