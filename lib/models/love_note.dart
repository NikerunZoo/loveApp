/// 小纸条模型 — 映射 LeanCloud 的 Note 表
///
/// 功能: 收发纸条、已读标记、收藏
/// 对比 WMS: 类似一个简单的 Entity，但没有对应数据库表（云端存）
class LoveNote {
  final String? objectId;      // LeanCloud 自动生成的 ID（创建时为空）
  final String fromUserId;     // 发送者
  final String fromUserName;   // 发送者昵称（用于显示）
  final String toUserId;       // 接收者
  final String content;        // 纸条内容
  final bool isRead;           // 已读标记
  final bool isStarred;        // 收藏标记
  final DateTime createdAt;    // 创建时间

  LoveNote({
    this.objectId,
    required this.fromUserId,
    required this.fromUserName,
    required this.toUserId,
    required this.content,
    this.isRead = false,       // = 默认值，创建时未读
    this.isStarred = false,    // = 默认值，创建时未收藏
    required this.createdAt,
  });

  /// 从 JSON 创建 — LeanCloud 查询返回的数据
  factory LoveNote.fromJson(Map<String, dynamic> json) {
    return LoveNote(
      objectId: json['objectId'],
      // fromUser 可能是 Pointer（{objectId: 'xxx'}）或完整对象
      fromUserId: json['fromUser']?['objectId'] ?? json['fromUserId'] ?? '',
      fromUserName: json['fromUserName'] ?? '',
      // toUser 同理
      toUserId: json['toUser']?['objectId'] ?? json['toUserId'] ?? '',
      content: json['content'] ?? '',
      isRead: json['isRead'] ?? false,
      isStarred: json['isStarred'] ?? false,
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  /// 转为创建格式 — LeanCloud Pointer 类型
  /// 注意: 创建时不需要 objectId，LeanCloud 自动生成
  Map<String, dynamic> toCreateJson() => {
        'fromUser': {
          '__type': 'Pointer',
          'className': '_User',
          'objectId': fromUserId,
        },
        'toUser': {
          '__type': 'Pointer',
          'className': '_User',
          'objectId': toUserId,
        },
        'content': content,
        'isRead': false,
        'isStarred': false,
      };
}
