import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:love_app/providers/auth_provider.dart';
import 'package:love_app/providers/note_provider.dart';
import 'package:love_app/widgets/quick_phrase_bar.dart';

/// 写纸条页面 — 大号输入框 + 快捷短语 + 发送按钮
class NoteComposeScreen extends StatefulWidget {
  const NoteComposeScreen({super.key});

  @override
  State<NoteComposeScreen> createState() => _NoteComposeScreenState();
}

class _NoteComposeScreenState extends State<NoteComposeScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 发送纸条
  Future<void> _send() async {
    final content = _controller.text.trim();
    if (content.isEmpty) {
      EasyLoading.showError('写点什么吧');
      return;
    }
    final auth = context.read<AuthProvider>();
    final couple = auth.couple;
    if (couple == null) {
      EasyLoading.showError('还未配对，无法发送');
      return;
    }
    final currentUser = auth.currentUser;
    if (currentUser == null) {
      EasyLoading.showError('请先登录');
      return;
    }
    // 找出对方的 id
    final partnerId = couple.user1?.id == currentUser.id
        ? couple.user2?.id
        : couple.user1?.id;
    if (partnerId == null) {
      EasyLoading.showError('对方还未加入配对');
      return;
    }

    try {
      await context.read<NoteProvider>().sendNote(
            fromUserId: currentUser.id,
            fromUserName: currentUser.nickname ?? '我',
            toUserId: partnerId,
            content: content,
          );
      EasyLoading.showSuccess('已发送');
      Navigator.pop(context); // 返回上一页
    } catch (e) {
      EasyLoading.showError('发送失败: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('写纸条'),
        actions: [
          TextButton(
            onPressed: _send,
            child: const Text('发送',
                style: TextStyle(color: Colors.white, fontSize: 16)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _controller,
                autofocus: true,    // 自动弹出键盘
                maxLines: null,     // 不限行数
                expands: true,      // 填满可用空间
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: '想对TA说什么...',
                  border: InputBorder.none,
                ),
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          // 底部快捷短语栏
          QuickPhraseBar(
            onTap: (phrase) {
              _controller.text +=
                  _controller.text.isEmpty ? phrase : '\n$phrase';
              _controller.selection = TextSelection.fromPosition(
                TextPosition(offset: _controller.text.length),
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
