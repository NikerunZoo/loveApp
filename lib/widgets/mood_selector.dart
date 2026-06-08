import 'package:flutter/material.dart';

/// 心情选择器 — 8个 emoji 按钮
///
/// 用法: MoodSelector(
///   selected: '😍',
///   onSelected: (emoji) => auth.updateMood(emoji),
/// )
///
/// 对比 WMS: 类似 RadioGroup，但更简单
class MoodSelector extends StatelessWidget {
  final String? selected;               // 当前选中的 emoji
  final ValueChanged<String> onSelected; // 选中回调（类似 OnCheckedChangeListener）

  /// 可选的心情列表
  static const moods = ['😍', '😊', '😐', '😔', '😤', '🥰', '😴', '🎉'];

  const MoodSelector({
    super.key,
    this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Wrap = 自动换行的流式布局（类似 Android 的 FlowLayout）
    return Wrap(
      spacing: 8, // 水平间距
      children: moods.map((emoji) {
        final isSelected = emoji == selected;
        return GestureDetector(
          // GestureDetector = 手势检测，类似 setOnClickListener
          onTap: () => onSelected(emoji),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              // 选中的有白色背景+白边框，未选中的半透明
              color: isSelected ? Colors.white : Colors.white.withOpacity(0.25),
              borderRadius: BorderRadius.circular(12),
              border: isSelected
                  ? Border.all(color: Colors.white, width: 2)
                  : null,
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 24)),
          ),
        );
      }).toList(), // .toList() = 把 Iterable 转成 List
    );
  }
}
