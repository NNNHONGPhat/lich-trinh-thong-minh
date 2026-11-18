import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/format.dart';

enum LocalAuthError { invalidCredentials, userExists, weakPassword }

class LocalAuthException implements Exception {
  const LocalAuthException(this.code);
  final LocalAuthError code;

  @override
  String toString() => 'LocalAuthException(${code.name})';
}

class LocalAccount {
  const LocalAccount({required this.id, required this.email});
  final String id;
  final String email;
}

/// Tài khoản lưu trên chính thiết bị (dùng khi chưa kết nối Supabase).
///
/// Mật khẩu không được lưu: chỉ lưu salt ngẫu nhiên + PBKDF2-HMAC-SHA256.
/// Lưu ý: đây là đăng nhập cục bộ để tách dữ liệu nhiều người dùng chung máy,
/// không thay thế xác thực máy chủ và không khôi phục được mật khẩu.
class LocalAuth {
  static const _kAccounts = 'auth.accounts';
  static const _kCurrent = 'auth.current';
  static const guestId = 'guest';
  static const _iterations = 10000;

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<List<Map<String, dynamic>>> _accounts() async {
    final raw = (await _prefs).getString(_kAccounts);
    return raw == null ? [] : (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  /// Id tài khoản đang đăng nhập (hoặc [guestId]); null = chưa đăng nhập.
  Future<String?> currentId() async => (await _prefs).getString(_kCurrent);

  Future<String?> emailOf(String id) async {
    for (final a in await _accounts()) {
      if (a['id'] == id) return a['email'] as String;
    }
    return null;
  }

  Future<LocalAccount> signUp(String email, String password) async {
    final normalized = email.trim().toLowerCase();
    if (password.length < 6) throw const LocalAuthException(LocalAuthError.weakPassword);
    final accounts = await _accounts();
    if (accounts.any((a) => a['email'] == normalized)) {
      throw const LocalAuthException(LocalAuthError.userExists);
    }
    final salt = _randomSalt();
    final account = {
      'id': newId(),
      'email': normalized,
      'salt': base64Encode(salt),
      'hash': base64Encode(hashPassword(password, salt)),
      'created_at': DateTime.now().toIso8601String(),
    };
    await (await _prefs).setString(_kAccounts, jsonEncode([...accounts, account]));
    return LocalAccount(id: account['id']!, email: normalized);
  }

  Future<LocalAccount> signIn(String email, String password) async {
    final normalized = email.trim().toLowerCase();
    for (final a in await _accounts()) {
      if (a['email'] != normalized) continue;
      final hash = hashPassword(password, base64Decode(a['salt'] as String));
      if (_constantTimeEquals(hash, base64Decode(a['hash'] as String))) {
        await (await _prefs).setString(_kCurrent, a['id'] as String);
        return LocalAccount(id: a['id'] as String, email: normalized);
      }
      break;
    }
    throw const LocalAuthException(LocalAuthError.invalidCredentials);
  }

  Future<void> continueAsGuest() async => (await _prefs).setString(_kCurrent, guestId);

  Future<void> signOut() async => (await _prefs).remove(_kCurrent);

  static List<int> _randomSalt() {
    final r = Random.secure();
    return List<int>.generate(16, (_) => r.nextInt(256));
  }

  /// PBKDF2-HMAC-SHA256, 32 byte.
  static List<int> hashPassword(String password, List<int> salt) {
    final hmac = Hmac(sha256, utf8.encode(password));
    final block = Uint8List.fromList([...salt, 0, 0, 0, 1]);
    var u = hmac.convert(block).bytes;
    final out = List<int>.from(u);
    for (var i = 1; i < _iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < out.length; j++) {
        out[j] ^= u[j];
      }
    }
    return out;
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
