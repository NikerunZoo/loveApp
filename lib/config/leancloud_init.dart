import 'dart:convert'; // JSON 编解码
import 'dart:math'; // Random 随机数
import 'package:http/http.dart' as http; // HTTP 请求，类似 OkHttp

/// LeanCloud 配置 — App ID、App Key、服务器地址
/// 在 LeanCloud 控制台创建应用后，替换下面的 YOUR_LEANCLOUD_APP_ID 和 YOUR_LEANCLOUD_APP_KEY
///
/// 对比 WMS 项目：
///   LeanCloud API  ≈  WMS 的 APIService (Retrofit)
///   http.post/get   ≈  retrofit 的 @POST/@GET 注解
///   jsonDecode()    ≈  Gson 自动解析
class LeanCloudConfig {
  // TODO: 在 https://console.leancloud.cn 创建应用后替换
  static const appId = 'YOUR_LEANCLOUD_APP_ID';
  static const appKey = 'YOUR_LEANCLOUD_APP_KEY';
  // LeanCloud 国际版域名格式: https://{appId前8位}.api.lncldglobal.com
  static const serverUrl = 'https://YOUR_APP_ID.api.lncldglobal.com';

  /// 每个请求必须带的 HTTP Headers（认证信息）
  static Map<String, String> get headers => {
        'X-LC-Id': appId,
        'X-LC-Key': appKey,
        'Content-Type': 'application/json',
      };
}

/// LeanCloud REST API 封装 — 替代 Retrofit + OkHttp
/// Dart 的 async/await 代替 RxJava 的 subscribeOn/observeOn
///
/// 用法示例:
///   final result = await LeanCloudAPI.post('/1.1/login', {'phone': '138...'});
class LeanCloudAPI {
  // http.Client = HTTP 连接池，复用 TCP 连接
  static final _client = http.Client();

  /// POST 请求 — 创建数据（注册、发纸条、创建配对）
  static Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    Map<String, String>? extraHeaders,
  }) async {
    final uri = Uri.parse('${LeanCloudConfig.serverUrl}$path');
    final headers = {...LeanCloudConfig.headers};
    if (extraHeaders != null) headers.addAll(extraHeaders);

    // await = 等待异步操作完成，不阻塞 UI 线程
    // 对比 WMS: Observable.subscribeOn(Schedulers.io())
    final response = await _client.post(
      uri,
      headers: headers,
      body: jsonEncode(body), // jsonEncode = Gson.toJson()
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body); // jsonDecode = Gson.fromJson()
    }
    throw Exception('LeanCloud API error: ${response.statusCode} ${response.body}');
  }

  /// GET 请求 — 查询数据（收纸条、查纪念日）
  static Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? extraHeaders,
  }) async {
    final uri = Uri.parse('${LeanCloudConfig.serverUrl}$path');
    final headers = {...LeanCloudConfig.headers};
    if (extraHeaders != null) headers.addAll(extraHeaders);
    final response = await _client.get(uri, headers: headers);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }
    throw Exception('LeanCloud API error: ${response.statusCode} ${response.body}');
  }

  /// PUT 请求 — 更新数据（标记已读、修改心情）
  static Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> body, {
    Map<String, String>? extraHeaders,
  }) async {
    final uri = Uri.parse('${LeanCloudConfig.serverUrl}$path');
    final headers = {...LeanCloudConfig.headers};
    if (extraHeaders != null) headers.addAll(extraHeaders);
    final response = await _client.put(
      uri,
      headers: headers,
      body: jsonEncode(body),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    }
    throw Exception('LeanCloud API error: ${response.statusCode} ${response.body}');
  }

  /// DELETE 请求 — 删除数据
  static Future<void> delete(String path) async {
    final uri = Uri.parse('${LeanCloudConfig.serverUrl}$path');
    final response = await _client.delete(uri, headers: LeanCloudConfig.headers);
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw Exception('LeanCloud API error: ${response.statusCode} ${response.body}');
  }
}
