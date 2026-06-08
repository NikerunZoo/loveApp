import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:love_app/models/love_note.dart';
import 'package:love_app/services/note_service.dart';
import 'package:love_app/utils/app_logger.dart';

/// 纸条状态管理 — Supabase 版本 + Realtime 订阅
class NoteProvider extends ChangeNotifier {
  final _noteService = NoteService();
  List<LoveNote> _received = [];
  List<LoveNote> _sent = [];
  bool _isLoading = false;
  bool _disposed = false;

  StreamSubscription<List<Map<String, dynamic>>>? _subscription;

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  List<LoveNote> get received => _received;
  List<LoveNote> get sent => _sent;
  bool get isLoading => _isLoading;
  int get unreadCount => _received.where((n) => !n.isRead).length;
  List<LoveNote> get starred => [
        ..._received.where((n) => n.isStarred),
        ..._sent.where((n) => n.isStarred),
      ];

  Future<void> loadNotes(String userId) async {
    AppLogger.start('[NoteProvider] loadNotes', params: {'userId': userId});
    _isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _noteService.getReceived(userId),
        _noteService.getSent(userId),
      ]);
      _received = results[0];
      _sent = results[1];
      AppLogger.log('[NoteProvider] loadNotes 完成',
          result: '收件=${_received.length}, 发件=${_sent.length}');

      // 订阅实时纸条推送
      _subscribeToRealtime(userId);
    } catch (e) {
      AppLogger.error('[NoteProvider] loadNotes', e, params: {'userId': userId});
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 订阅 Realtime：对方发纸条时实时刷新
  void _subscribeToRealtime(String userId) {
    _subscription?.cancel();

    _subscription = Supabase.instance.client
        .from('note')
        .stream(primaryKey: ['id'])
        .eq('to_user_id', userId)
        .listen((data) {
      if (_disposed) return;
      AppLogger.log('[NoteProvider] Realtime 收到新纸条: ${data.length}条');
      _received = data.map((j) => LoveNote.fromSupabase(j)).toList();
      notifyListeners();
    });

    AppLogger.log('[NoteProvider] Realtime 订阅已开启');
  }

  Future<void> sendNote({
    required String fromUserId,
    required String fromUserName,
    required String toUserId,
    required String content,
  }) async {
    AppLogger.start('[NoteProvider] sendNote',
        params: {'toUserId': toUserId, 'contentLength': content.length});
    try {
      final note = LoveNote(
        fromUserId: fromUserId,
        fromUserName: fromUserName,
        toUserId: toUserId,
        content: content,
        createdAt: DateTime.now(),
      );
      await _noteService.send(note);
      _sent.insert(0, note);
      notifyListeners();
      AppLogger.log('[NoteProvider] sendNote 发送成功');
    } catch (e) {
      AppLogger.error('[NoteProvider] sendNote', e, params: {'toUserId': toUserId});
      rethrow;
    }
  }

  Future<void> markAsRead(LoveNote note) async {
    if (note.isRead || note.id == null) {
      AppLogger.log('[NoteProvider] markAsRead 跳过（已读或无ID）');
      return;
    }
    AppLogger.start('[NoteProvider] markAsRead', params: {'noteId': note.id});
    try {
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
        AppLogger.log('[NoteProvider] markAsRead UI已更新');
      }
    } catch (e) {
      AppLogger.error('[NoteProvider] markAsRead', e, params: {'noteId': note.id});
    }
  }

  Future<void> toggleStar(LoveNote note) async {
    if (note.id == null) {
      AppLogger.log('[NoteProvider] toggleStar 跳过（无ID）');
      return;
    }
    AppLogger.start('[NoteProvider] toggleStar',
        params: {'noteId': note.id, '当前收藏': note.isStarred});
    try {
      await _noteService.toggleStar(note.id!, note.isStarred);
      final toggled = LoveNote(
        id: note.id,
        fromUserId: note.fromUserId,
        fromUserName: note.fromUserName,
        toUserId: note.toUserId,
        content: note.content,
        isRead: note.isRead,
        isStarred: !note.isStarred,
        createdAt: note.createdAt,
      );
      final rIdx = _received.indexWhere((n) => n.id == note.id);
      if (rIdx >= 0) _received[rIdx] = toggled;
      final sIdx = _sent.indexWhere((n) => n.id == note.id);
      if (sIdx >= 0) _sent[sIdx] = toggled;
      notifyListeners();
      AppLogger.log('[NoteProvider] toggleStar 成功', result: '新状态=${!note.isStarred}');
    } catch (e) {
      AppLogger.error('[NoteProvider] toggleStar', e, params: {'noteId': note.id});
    }
  }
}
