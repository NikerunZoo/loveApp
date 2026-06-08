import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:love_app/providers/auth_provider.dart';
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
          // 收藏
          _buildList(noteProvider.starred, auth, noteProvider, true),
        ],
      ),
    );
  }

  Widget _buildList(List list, AuthProvider auth, NoteProvider note, bool isSent) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final note = list[index];
        return NoteCard(
          note: note,
          isSent: isSent,
          onTap: () => note.markAsRead(note, auth.sessionToken!),
          onStar: () => note.toggleStar(note, auth.sessionToken!),
        );
      },
    );
  }
}
