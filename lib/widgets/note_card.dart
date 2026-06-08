import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // 日期格式化
import 'package:love_app/config/app_colors.dart';
import 'package:love_app/models/love_note.dart';

/// 纸条卡片 — 纸条列表中每条纸条的样式
///
/// 用法: NoteCard(note: note, isSent: false, onTap: () {}, onStar: () {})
///
/// 对比 WMS: 类似 RecyclerView 的 item 布局 + ViewHolder
/// 但 Flutter 中不需要 Adapter，直接用 ListView.builder
class NoteCard extends StatelessWidget {
  final LoveNote note;
  final bool isSent;     // true = 发出的, false = 收到的
  final VoidCallback? onTap;   // 点击回调（? = 可选，类似 @Nullable）
  final VoidCallback? onStar;  // 收藏回调

  const NoteCard({
    super.key,
    required this.note,
    this.isSent = false,
    this.onTap,
    this.onStar,
  });

  @override
  Widget build(BuildContext context) {
    // DateFormat = 类似 Java 的 SimpleDateFormat
    final dateStr = DateFormat('MM/dd HH:mm').format(note.createdAt);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      // Material = 给 InkWell 提供水波纹效果
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        elevation: 1,                         // 轻微阴影
        shadowColor: AppColors.light,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // CircleAvatar = 圆形头像
                CircleAvatar(
                  radius: 20,
                  backgroundColor: isSent
                      ? AppColors.light
                      : AppColors.accent.withOpacity(0.2),
                  child: Text(
                    isSent ? '💌' : '💬',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 12),
                // Expanded = 占满剩余空间，类似 android:layout_weight="1"
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        note.content,
                        style: const TextStyle(fontSize: 15, height: 1.4),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        dateStr,
                        style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                      ),
                    ],
                  ),
                ),
                // 右侧操作区
                Column(
                  children: [
                    GestureDetector(
                      onTap: onStar,
                      child: Icon(
                        note.isStarred ? Icons.star : Icons.star_border,
                        color: note.isStarred
                            ? AppColors.accent
                            : Colors.grey[300],
                        size: 22,
                      ),
                    ),
                    // 未读红点 — 只有收到的且未读的才显示
                    if (!isSent && !note.isRead) ...[
                      const SizedBox(height: 6),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
