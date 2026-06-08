import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:love_app/config/app_colors.dart';
import 'package:love_app/models/diary_entry.dart';
import 'package:love_app/providers/auth_provider.dart';
import 'package:love_app/services/diary_service.dart';
import 'package:intl/intl.dart';

/// 恋爱日记页 — 两人共享的日记本
class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  final _service = DiaryService();
  List<DiaryEntry> _entries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    final coupleId = auth.couple?.id;
    if (coupleId != null) {
      _entries = await _service.getByCouple(coupleId);
    }
    setState(() => _loading = false);
  }

  Future<void> _add() async {
    final auth = context.read<AuthProvider>();
    final coupleId = auth.couple?.id;
    final userId = auth.currentUser?.id;
    if (coupleId == null || userId == null) return;

    String content = '';
    String mood = '😊';
    final moods = ['😊', '🥰', '😍', '😐', '😔', '😤', '🎉', '😴'];

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('今天发生了什么？',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              // 心情选择
              Wrap(
                spacing: 6,
                children: moods.map((m) {
                  final selected = m == mood;
                  return GestureDetector(
                    onTap: () => setState(() => mood = m),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.light : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                        border: selected
                            ? Border.all(color: AppColors.primary, width: 2)
                            : null,
                      ),
                      child: Text(m, style: const TextStyle(fontSize: 24)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              // 内容输入
              TextField(
                autofocus: true,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: '记录今天的甜蜜...',
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => content = v,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (content.trim().isEmpty) {
                      EasyLoading.showError('写点什么吧');
                      return;
                    }
                    Navigator.pop(ctx, true);
                  },
                  child: const Text('保存日记'),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );

    if (result == true && content.trim().isNotEmpty) {
      try {
        await _service.add(DiaryEntry(
          userId: userId,
          coupleId: coupleId,
          content: content.trim(),
          moodEmoji: mood,
          createdAt: DateTime.now(),
        ));
        EasyLoading.showSuccess('日记已保存');
        _load();
      } catch (e) {
        EasyLoading.showError('保存失败');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final currentUserId = auth.currentUser?.id;

    return Scaffold(
      appBar: AppBar(title: const Text('恋爱日记')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: _entries.isEmpty
                  ? _buildEmpty()
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _entries.length + 1, // +1 for hint footer
                      itemBuilder: (context, index) {
                        if (index == _entries.length) {
                          return _buildHint();
                        }
                        final entry = _entries[index];
                        final isMe = entry.userId == currentUserId;
                        return _buildEntry(entry, isMe);
                      },
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: _add,
        backgroundColor: AppColors.accent,
        child: const Icon(Icons.edit, color: Colors.white),
      ),
    );
  }

  Widget _buildEmpty() {
    return ListView(
      children: [
        const SizedBox(height: 80),
        const Center(
          child: Column(
            children: [
              Text('📝', style: TextStyle(fontSize: 64)),
              SizedBox(height: 16),
              Text('还没有日记',
                  style: TextStyle(fontSize: 18, color: AppColors.textLight)),
              SizedBox(height: 8),
              Text('点击右下角写第一篇日记吧',
                  style: TextStyle(fontSize: 14, color: AppColors.textLight)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHint() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Text('💡 长按日记可删除',
            style: TextStyle(fontSize: 12, color: AppColors.textLight)),
      ),
    );
  }

  Widget _buildEntry(DiaryEntry entry, bool isMe) {
    final dateStr = DateFormat('MM/dd HH:mm').format(entry.createdAt);
    return GestureDetector(
      onLongPress: () => _deleteEntry(entry),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isMe) const Spacer(flex: 1),
            Flexible(
              flex: 8,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                color: isMe ? AppColors.light : Colors.white,
                borderRadius: BorderRadius.circular(14).copyWith(
                  bottomLeft: isMe ? const Radius.circular(4) : const Radius.circular(14),
                  bottomRight: !isMe ? const Radius.circular(4) : const Radius.circular(14),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(entry.moodEmoji, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 6),
                      Text(isMe ? '我' : 'TA',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey[500])),
                      const Spacer(),
                      Text(dateStr,
                          style: TextStyle(fontSize: 11, color: Colors.grey[400])),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    entry.content,
                    style: const TextStyle(fontSize: 15, height: 1.5),
                  ),
                ],
              ),
            ),
          ),
          if (isMe) const Spacer(flex: 1),
        ],
      ),
    ),
    );
  }

  Future<void> _deleteEntry(DiaryEntry entry) async {
    if (entry.id == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除日记'),
        content: const Text('确定要删除这条日记吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent),
            child: const Text('删除', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        final userId = context.read<AuthProvider>().currentUser?.id ?? '';
        await _service.delete(entry.id!, userId);
        EasyLoading.showSuccess('已删除');
        _load();
      } catch (e) {
        EasyLoading.showError('删除失败');
      }
    }
  }
}
