import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:love_app/utils/app_logger.dart';

/// 文件存储服务 — Supabase Storage
///
/// 保存照片到 Supabase Storage bucket "photos"
/// 每张照片路径: photos/{coupleId}/{timestamp}_{userId}.jpg
class StorageService {
  final _storage = Supabase.instance.client.storage;

  /// 上传照片
  Future<String?> uploadPhoto({
    required File file,
    required String coupleId,
    required String userId,
  }) async {
    AppLogger.start('[StorageService] uploadPhoto', params: {'coupleId': coupleId});
    try {
      final ext = file.path.split('.').last;
      final path = '$coupleId/${DateTime.now().millisecondsSinceEpoch}_$userId.$ext';
      await _storage.from('photo').upload(path, file);
      final url = _storage.from('photo').getPublicUrl(path);
      AppLogger.log('[StorageService] uploadPhoto 成功', result: url);
      return url;
    } catch (e) {
      AppLogger.error('[StorageService] uploadPhoto', e);
      return null;
    }
  }

  /// 从公开 URL 解析出存储路径并删除
  Future<void> deleteByUrl(String url) async {
    AppLogger.start('[StorageService] deleteByUrl', params: {'url': url});
    try {
      // URL 格式: https://<project>.supabase.co/storage/v1/object/public/photo/<path>
      final marker = '/public/photo/';
      final idx = url.indexOf(marker);
      if (idx == -1) {
        AppLogger.log('[StorageService] deleteByUrl 无法解析路径');
        return;
      }
      final path = url.substring(idx + marker.length);
      await _storage.from('photo').remove([path]);
      AppLogger.log('[StorageService] deleteByUrl 成功');
    } catch (e) {
      AppLogger.error('[StorageService] deleteByUrl', e);
    }
  }
}
