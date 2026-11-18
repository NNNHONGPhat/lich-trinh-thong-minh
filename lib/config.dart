/// Cấu hình Supabase truyền qua --dart-define để không commit key vào code:
///
///   flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
///               --dart-define=SUPABASE_ANON_KEY=eyJ...
///
/// Không truyền thì app chạy chế độ offline, dữ liệu lưu trên máy.
class AppConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Nút "Tiếp tục với Facebook": tắt cho tới khi app Meta được duyệt (Live).
  /// Bật lại: build với --dart-define=FACEBOOK_LOGIN=true.
  static const facebookLogin = bool.fromEnvironment('FACEBOOK_LOGIN');

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
