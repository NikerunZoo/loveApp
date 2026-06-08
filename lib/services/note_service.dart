import 'package:love_app/config/leancloud_init.dart';
import 'package:love_app/models/love_note.dart';

/// 纸条服务 — 发送、查询、标记已读、收藏
///
/// LeanCloud 查询语法（类似 MongoDB）:
///   where={"toUser":{"__type":"Pointer","objectId":"xxx"}}
///   相当于 SQL: SELECT * FROM Note WHERE toUser = 'xxx'
///
///   order=-createdAt
///   相当于 SQL: ORDER BY createdAt DESC（- 前缀 = 降序）
class NoteService {
  /// 发送纸条
  static Future<void> send(LoveNote note) async {
    await LeanCloudAPI.post('/1.1/classes/Note', note.toCreateJson());
  }

  /// 获取收到的纸条（按时间倒序，最新在前）
  static Future<List<LoveNote>> getReceived({
    required String userId,
    required String sessionToken,
  }) async {
    final result = await LeanCloudAPI.get(
      '/1.1/classes/Note?where={"toUser":{"__type":"Pointer","className":"_User","objectId":"$userId"}}&order=-createdAt&limit=50',
      extraHeaders: {'X-LC-Session': sessionToken},
    );
    // map() = Java 的 stream().map()
    // (j) => LoveNote.fromJson(j) = Lambda 表达式
    return (result['results'] as List)
        .map((j) => LoveNote.fromJson(j))
        .toList();
  }

  /// 获取发出的纸条
  static Future<List<LoveNote>> getSent({
    required String userId,
    required String sessionToken,
  }) async {
    final result = await LeanCloudAPI.get(
      '/1.1/classes/Note?where={"fromUser":{"__type":"Pointer","className":"_User","objectId":"$userId"}}&order=-createdAt&limit=50',
      extraHeaders: {'X-LC-Session': sessionToken},
    );
    return (result['results'] as List)
        .map((j) => LoveNote.fromJson(j))
        .toList();
  }

  /// 标记已读
  static Future<void> markRead(String noteId, String sessionToken) async {
    await LeanCloudAPI.put(
      '/1.1/classes/Note/$noteId',
      {'isRead': true},
      extraHeaders: {'X-LC-Session': sessionToken},
    );
  }

  /// 切换收藏状态 — !isStarred = 取反
  static Future<void> toggleStar(
    String noteId,
    bool isStarred,
    String sessionToken,
  ) async {
    await LeanCloudAPI.put(
      '/1.1/classes/Note/$noteId',
      {'isStarred': !isStarred}, // ！取反 = 切换
      extraHeaders: {'X-LC-Session': sessionToken},
    );
  }
}
