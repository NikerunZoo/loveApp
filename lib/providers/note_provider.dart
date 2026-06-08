import 'package:flutter/material.dart';
import 'package:love_app/models/love_note.dart';
import 'package:love_app/services/note_service.dart';

/// 纸条状态管理 — Supabase 版本
class NoteProvider extends ChangeNotifier {
  final _noteService = NoteService();
  List<LoveNote> _received = [];
  List<LoveNote> _sent = [];
  bool _isLoading = false;

  List<LoveNote> get received => _received;
  List<LoveNote> get sent => _sent;
  bool get isLoading => _isLoading;
  int get unreadCount => _received.where((n) => !n.isRead).length;
  List<LoveNote> get starred => [
        ..._received.where((n) => n.isStarred),
        ..._sent.where((n) => n.isStarred),
      ];

  Future<void> loadNotes(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _noteService.getReceived(userId),
        _noteService.getSent(userId),
      ]);
      _received = results[0];
      _sent = results[1];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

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
    await _noteService.send(note);
  }

  Future<void> markAsRead(LoveNote note) async {
    if (note.isRead || note.id == null) return;
    await _noteService.markRead(note.id!);
    final idx = _received.indexWhere((n) => n.id == note.id);
    if (idx >= 0) {
      _received[idx] = LoveNote(
        id: note.id,
        fromUserId: note.fromUserId,
        fromUserName: note.fromUserName,
        toUserId: note.toUserId,
        content: note.content,
        isRead: true,
        isStarred: note.isStarred,
        createdAt: note.createdAt,
      );
      notifyListeners();
    }
  }

  Future<void> toggleStar(LoveNote note) async {
    if (note.id == null) return;
    await _noteService.toggleStar(note.id!, note.isStarred);
    final idx = _received.indexWhere((n) => n.id == note.id);
    if (idx >= 0) {
      _received[idx] = LoveNote(
        id: note.id,
        fromUserId: note.fromUserId,
        fromUserName: note.fromUserName,
        toUserId: note.toUserId,
        content: note.content,
        isRead: note.isRead,
        isStarred: !note.isStarred,
        createdAt: note.createdAt,
      );
      notifyListeners();
    }
  }
}
