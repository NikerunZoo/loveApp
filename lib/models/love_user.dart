/// 用户模型 — 映射 LeanCloud 的 _User 表
///
/// 对比 WMS 项目:
///   LoveUser = 对应 WMS 的 BaseDeptEntity、WmsWhEntity 等实体类
///   fromJson() = Gson 自动解析
///   toJson()   = Gson 自动序列化
///
/// Dart 特点:
///   - 没有 private/public 关键字，_ 前缀 = 私有
///   - 构造函数的 this.xxx 自动赋值（不需要 this.xxx = xxx）
///   - final = 不可变（类似 Java 的 final，但 Dart 中更推荐）
///   - ? 表示可空 (nullable)
///   - factory 构造函数 = 可以返回不同类型的对象
class LoveUser {
  final String objectId;           // LeanCloud 自动生成的唯一 ID
  final String? nickname;          // ? = 可空，可能还没设置
  final String? mobilePhoneNumber; // 手机号
  final String? coupleId;          // 属于哪对情侣（Pointer 的 objectId）
  final String? moodEmoji;         // 今日心情 emoji
  final String? sessionToken;      // 登录凭证

  /// 构造函数 — Dart 中 this.xxx 直接赋值
  /// required = 必填参数，不传会编译报错
  LoveUser({
    required this.objectId,
    this.nickname,
    this.mobilePhoneNumber,
    this.coupleId,
    this.moodEmoji,
    this.sessionToken,
  });

  /// 从 JSON Map 创建对象 — 相当于 Java 的 new Gson().fromJson()
  /// factory = 可以返回 null 或缓存的对象
  /// ?? '' = 如果左边为 null，用右边的默认值（类似 Java 的 Optional.orElse()）
  factory LoveUser.fromJson(Map<String, dynamic> json) {
    return LoveUser(
      objectId: json['objectId'] ?? '',
      nickname: json['nickname'],
      mobilePhoneNumber: json['mobilePhoneNumber'],
      coupleId: json['coupleId'],
      moodEmoji: json['moodEmoji'],
      sessionToken: json['sessionToken'],
    );
  }

  /// 转为 JSON Map — 相当于 Java 的 new Gson().toJson()
  /// => 是单行 return 的简写，类似 Java 的 Lambda
  Map<String, dynamic> toJson() => {
        'objectId': objectId,
        'nickname': nickname,
        'mobilePhoneNumber': mobilePhoneNumber,
        'coupleId': coupleId,
        'moodEmoji': moodEmoji,
        'sessionToken': sessionToken,
      };
}
