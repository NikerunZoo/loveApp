import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:love_app/config/app_colors.dart';
import 'package:love_app/providers/auth_provider.dart';
import 'package:love_app/services/storage_service.dart';
import 'package:intl/intl.dart';

/// 回忆墙 — 情侣共享相册
class AlbumScreen extends StatefulWidget {
  const AlbumScreen({super.key});

  @override
  State<AlbumScreen> createState() => _AlbumScreenState();
}

class _AlbumScreenState extends State<AlbumScreen> {
  final _picker = ImagePicker();
  final _storage = StorageService();
  List<Map<String, dynamic>> _photos = [];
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
      try {
        final results = await Supabase.instance.client
            .from('photo')
            .select()
            .eq('couple_id', coupleId)
            .order('created_at', ascending: false);
        _photos = results.map((j) => Map<String, dynamic>.from(j)).toList();
      } catch (_) {}
    }
    setState(() => _loading = false);
  }

  Future<void> _pickAndUpload() async {
    final auth = context.read<AuthProvider>();
    final coupleId = auth.couple?.id;
    final userId = auth.currentUser?.id;
    if (coupleId == null || userId == null) return;

    // 选择来源：相机 or 相册
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.camera_alt, size: 40, color: AppColors.primary),
                  SizedBox(height: 8),
                  Text('拍照'),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.photo_library, size: 40, color: AppColors.primary),
                  SizedBox(height: 8),
                  Text('相册'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      final xfile = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 80,
      );
      if (xfile == null) return;

      EasyLoading.show(status: '上传中...');
      final file = File(xfile.path);

      // 上传到 Storage
      final url = await _storage.uploadPhoto(
        file: file,
        coupleId: coupleId,
        userId: userId,
      );
      if (url == null) throw Exception('上传失败');

      // 写入 photo 表
      await Supabase.instance.client.from('photo').insert({
        'url': url,
        'user_id': userId,
        'couple_id': coupleId,
      });

      EasyLoading.dismiss();
      EasyLoading.showSuccess('上传成功');
      _load();
    } catch (e) {
      EasyLoading.dismiss();
      EasyLoading.showError('上传失败: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final currentUserId = auth.currentUser?.id;

    return Scaffold(
      appBar: AppBar(
        title: const Text('回忆墙'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_a_photo),
            onPressed: _pickAndUpload,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _photos.isEmpty
              ? _buildEmpty()
              : RefreshIndicator(
                  onRefresh: _load,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                    ),
                    itemCount: _photos.length,
                    itemBuilder: (context, index) {
                      final photo = _photos[index];
                      final isMe = photo['user_id'] == currentUserId;
                      return GestureDetector(
                        onTap: () => _preview(photo),
                        onLongPress: () => _deletePhoto(photo),
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(
                                  image: NetworkImage(photo['url'] ?? ''),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.black45,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  isMe ? '我' : 'TA',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 10),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🖼️', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text('还没有照片',
              style: TextStyle(fontSize: 18, color: AppColors.textLight)),
          const SizedBox(height: 8),
          const Text('点击右上角上传第一张照片吧',
              style: TextStyle(fontSize: 14, color: AppColors.textLight)),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _pickAndUpload,
            icon: const Icon(Icons.add_a_photo),
            label: const Text('上传照片'),
          ),
        ],
      ),
    );
  }

  Future<void> _deletePhoto(Map<String, dynamic> photo) async {
    final auth = context.read<AuthProvider>();
    final userId = auth.currentUser?.id;
    if (userId == null || photo['user_id'] != userId) {
      EasyLoading.showError('只能删除自己的照片');
      return;
    }
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除照片'),
        content: const Text('确定要删除这张照片吗？'),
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
        // 删数据库记录
        await Supabase.instance.client.from('photo').delete().eq('id', photo['id']);
        // 删 Storage 文件
        await _storage.deleteByUrl(photo['url'] ?? '');
        EasyLoading.showSuccess('已删除');
        _load();
      } catch (e) {
        EasyLoading.showError('删除失败');
      }
    }
  }

  void _preview(Map<String, dynamic> photo) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullScreenImage(
          url: photo['url'] ?? '',
          caption: photo['caption']?.toString(),
          date: photo['created_at']?.toString(),
        ),
      ),
    );
  }
}

/// 全屏图片预览
class _FullScreenImage extends StatelessWidget {
  final String url;
  final String? caption;
  final String? date;

  const _FullScreenImage({required this.url, this.caption, this.date});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(url, fit: BoxFit.contain),
            ),
            if (caption != null) ...[
              const SizedBox(height: 12),
              Text(caption!,
                  style: const TextStyle(color: Colors.white, fontSize: 16)),
            ],
            if (date != null) ...[
              const SizedBox(height: 8),
              Text(
                DateFormat('yyyy.MM.dd').format(DateTime.parse(date!)),
                style: TextStyle(color: Colors.grey[400], fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
