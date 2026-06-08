import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // Supabase SDK
import 'package:love_app/config/app_colors.dart';
import 'package:love_app/config/supabase_init.dart';
import 'package:love_app/providers/auth_provider.dart';
import 'package:love_app/providers/home_provider.dart';
import 'package:love_app/providers/note_provider.dart';
import 'package:love_app/screens/splash_screen.dart';

/// App 入口 — 相当于 WMS 项目中 MyApplication + 第一个 Activity
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 初始化 Supabase — 类似 WMS 中 MyApplication.onCreate() 初始化 Retrofit
  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.anonKey,
  );
  runApp(const LoveApp());
}

/// 根 Widget — 整个 App 从这里开始构建
/// StatelessWidget = 无状态的 Widget，类似 Android 中不需要动态更新的 View
class LoveApp extends StatelessWidget {
  const LoveApp({super.key}); // super.key 允许父 Widget 传递 Key

  @override
  Widget build(BuildContext context) {
    // MultiProvider = 同时注册多个 Provider（类似 WMS 中注册多个 Presenter）
    // context.watch<T>() 可以在任意子 Widget 中获取 Provider 状态
    return MultiProvider(
      providers: [
        // ChangeNotifierProvider = Provider 的一种，数据变化时通知 UI 刷新
        // create: (_) => AuthProvider()  = 懒加载，第一次使用时创建
        // 对比 WMS: mPresenter = new AuthPresenter(); mPresenter.attachView(this);
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => NoteProvider()),
      ],
      child: MaterialApp(
        title: '属于我们',
        debugShowCheckedModeBanner: false, // 去掉右上角的 Debug 横幅
        // ThemeData = 全局主题
        theme: ThemeData(
          // ColorScheme.fromSeed = 根据种子色自动生成一整套配色方案
          colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.primary, // 天空蓝 #7EC8E3
            primary: AppColors.primary,
          ),
          scaffoldBackgroundColor: AppColors.background, // 页面背景 = 白色
          // AppBar 全局样式
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0, // 无阴影，扁平风格
            centerTitle: true, // 标题居中
          ),
          // Button 全局样式
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12), // 圆角 12px
              ),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
            ),
          ),
          // 全局页面过渡动画：从右滑入（iOS 风格）
          pageTransitionsTheme: PageTransitionsTheme(
            builders: {
              TargetPlatform.android: const CupertinoPageTransitionsBuilder(),
              TargetPlatform.iOS: const CupertinoPageTransitionsBuilder(),
            },
          ),
        ),
        home: const SplashScreen(), // 首页 = 启动页
        builder: EasyLoading.init(), // 全局 Loading 动画
      ),
    );
  }
}
