/// Lọc sự kiện tài khoản: chỉ báo cho giao diện khi người dùng THẬT SỰ thay đổi
/// hoặc khi vừa mở link / nhập mã khôi phục mật khẩu. Việc phiên tự gia hạn thì bỏ qua,
/// nếu không màn đang mở sẽ bị đóng giữa chừng.
class AuthEventFilter {
  AuthEventFilter(this._uid);

  String? _uid;

  /// Đang chờ người dùng đặt mật khẩu mới.
  bool recovering = false;

  /// Trả về true nếu giao diện cần cập nhật.
  bool accept({required bool isRecovery, required String? uid}) {
    if (isRecovery && uid != null) {
      _uid = uid;
      recovering = true;
      return true;
    }
    if (uid == _uid) return false;
    _uid = uid;
    if (uid == null) recovering = false;
    return true;
  }
}
