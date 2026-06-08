import 'package:flutter/material.dart';
import 'package:love_app/config/app_colors.dart';

/// 启动页 — App 打开后的第一个画面
/// StatelessWidget = 不需要状态的 Widget（内容不变）
/// 对比 WMS: 一个不需要 findViewById 的 Activity
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  /// build() = 绘制 UI，相当于 WMS Activity 的 onCreate + 布局 XML
  /// 每次数据变化，Flutter 会重新调用 build()，这叫"声明式 UI"
  @override
  Widget build(BuildContext context) {
    // Container = 一个矩形区域，类似 Android 的 View + background
    return Container(
      // decoration = 背景装饰（渐变、圆角、阴影等）
      decoration: const BoxDecoration(gradient: AppColors.gradient),
      // Center = 居中布局，类似 android:gravity="center"
      child: const Center(
        // Column = 垂直排列子元素，类似 LinearLayout vertical
        // mainAxisSize.min = 只占用子元素需要的空间，不填满整屏
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Text = 文本控件，类似 TextView
            Text('💕', style: TextStyle(fontSize: 64)),
            // SizedBox = 空白间距，类似 android:layout_marginTop
            SizedBox(height: 16),
            Text(
              '属于我们',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold, // 粗体
              ),
            ),
          ],
        ),
      ),
    );
  }
}
