import 'package:flutter/material.dart';
import 'package:love_app/models/love_note.dart';
import 'package:love_app/services/note_service.dart';

/// 纸条状态管理 — 收件箱、发件箱、收藏夹、未读数
/// ChangeNotifier = 数据变了就 notifyListeners()，UI 自动刷
///
/// 对比 WMS:
///   NoteProvider = 纸条功能的 Presenter
///   received/sent/starred = Presenter 中的数据列表
class NoteProvider extends ChangeNotifier {
  List<LoveNote> _received = [];  // 收到的纸条
  List<LoveNote> _sent = [];      // 发出的纸条
  bool _isLoading = false;

  // ===== 公开 getter =====
  List<LoveNote> get received => _received;
  List<LoveNote> get sent => _sent;
  bool get isLoading => _isLoading;

  /// 未读数量 — where() 过滤 + .length 计数
  /// 对比 Java: notes.stream().filter(n -> !n.isRead).count()
  int get unreadCount => _received.where((n) => !n.isRead).length;

  /// 收藏列表 — 收到的 + 发出的 中所有 isStarred 的
  List<LoveNote> get starred => [
        ..._received.where((n) => n.isStarred),
        ..._sent.where((n) => n.isStarred),
      ];

  /// 从 LeanCloud 加载所有纸条
  Future<void> loadNotes({
    required String userId,
    required String sessionToken,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      // Future.wait = 同时发起两个请求，等两个都完成
      // 对比 WMS: Observable.zip(api1, api2, ...)
      final results = await Future.wait([
        NoteService.getReceived(userId: userId, sessionToken: sessionToken),
        NoteService.getSent(userId: userId, sessionToken: sessionToken),
      ]);
      _received = results[0] as List<LoveNote>;
      _sent = results[1] as List<LoveNote>;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 发送纸条
  Future<void> sendNote({
    required String fromUserId,
    required String fromUserName,
    required String toUserId,
    required String content,
  }) async {
    final note = LoveNote(
      fromUserId: fromUserId,
      fromUserName: fromUserName,
      toUserId: toUserId,
      content: content,
      createdAt: DateTime.now(),
    );
    await NoteService.send(note);
    // 发送成功后不立即刷新列表，下次进入纸条页面时 reload
  }

  /// 标记为已读
  Future<void> markAsRead(LoveNote note, String sessionToken) async {
    if (note.isRead || note.objectId == null) return;
    await NoteService.markRead(note.objectId!, sessionToken);
    // 本地更新状态（乐观更新）
    final idx = _received.indexWhere((n) => n.objectId == note.objectId);
    if (idx >= 0) {
      _received[idx] = LoveNote.fromJson({
        'objectId': note.objectId,
        'fromUserId': note.fromUserId,
        'fromUserName': note.fromUserName,
        'toUserId': note.toUserId,
        'content': note.content,
        'isRead': true,              // ← 标记为已读
        'isStarred': note.isStarred,
        'createdAt': note.createdAt.toIso8601String(),
      });
      notifyListeners(); // UI 刷新，红点消失
    }
  }

  /// 切换收藏
  Future<void> toggleStar(LoveNote note, String sessionToken) async {
    if (note.objectId == null) return;
    await NoteService.toggleStar(note.objectId!, note.isStarred, sessionToken);
    // 本地更新
    final idx = _received.indexWhere((n) => n.objectId == note.objectId);
    if (idx >= 0) {
      _received[idx] = LoveNote.fromJson({
        'objectId': note.objectId,
        'fromUserId': note.fromUserId,
        'fromUserName': note.fromUserName,
        'toUserId': note.toUserId,
        'content': note.content,
        'isRead': note.isRead,
        'isStarred': !note.isStarred, // ← 切换
        'createdAt': note.createdAt.toIso8601String(),
      });
      notifyListeners();
    }
  }
}
