/// Supabase 配置 — Firebase 的开源替代品
///
/// 相比 LeanCloud:
///   - 自带 Flutter SDK，不需要手写 HTTP 请求
///   - 实时数据库（WebSocket 推送）
///   - PostgreSQL 数据库（完整 SQL 查询）
///   - 内置认证系统（手机验证码登录）
///
/// supabase.from('table').select() = 一行代码完成 REST API 调用
class SupabaseConfig {
  static const url = 'https://xcawlsthoenofziaobgl.supabase.co';
  static const anonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhjYXdsc3Rob2Vub2Z6aWFvYmdsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODA4ODE1MjIsImV4cCI6MjA5NjQ1NzUyMn0.7hbUgeJaFQjxzene-CeIexnUmxr1-8aJdvN8WLBcEmo';
}
