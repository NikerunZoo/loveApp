import 'package:flutter/material.dart';
import 'package:love_app/config/app_colors.dart';
import 'package:love_app/config/app_strings.dart';

/// 快捷短语栏 — 写纸条时的水平滚动快捷按钮
///
/// 横向滚动的 chips，"想你了" "晚安" 等一键发送
///
/// 对比 WMS: 类似预设文本的 RecyclerView，但不需要 Adapter
class QuickPhraseBar extends StatelessWidget {
  final ValueChanged<String> onTap; // 选中回调，把短语传回去

  const QuickPhraseBar({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // SizedBox 限定高度 = Android 的 android:layout_height="44dp"
    return SizedBox(
      height: 44,
      // ListView.separated = 带分隔线的列表
      // scrollDirection: Axis.horizontal = 横向滚动
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: AppStrings.quickPhrases.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () => onTap(AppStrings.quickPhrases[index]),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.light,
                borderRadius: BorderRadius.circular(20), // 胶囊形状
              ),
              child: Text(
                AppStrings.quickPhrases[index],
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textDark,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
