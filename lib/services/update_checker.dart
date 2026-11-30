import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

/// Một bản phát hành mới hơn bản đang cài.
class AppUpdate {
  const AppUpdate({required this.version, required this.notes, required this.downloadUrl});

  final String version;
  final String notes;
  final String downloadUrl;
}

/// Kiểm tra bản mới trên trang tải công khai (GitHub Releases).
class UpdateChecker {
  UpdateChecker._();

  static const _repo = 'lichtrinhthongminh/lichtrinhthongminh.github.io';

  /// Link tải bản mới nhất (luôn trỏ tới bản mới nhất).
  static const latestApk = 'https://github.com/$_repo/releases/latest/download/lich-trinh-thong-minh.apk';

  /// Chỉ kiểm tra trên điện thoại Android thật (không trên web, không khi chạy test).
  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android && !Platform.environment.containsKey('FLUTTER_TEST');

  /// Phiên bản đang cài (đọc một lần lúc mở app), rỗng nếu không đọc được.
  static String installed = '';

  /// Phiên bản đang cài, vd. "1.3.0".
  static Future<String> currentVersion() async {
    if (installed.isNotEmpty) return installed;
    try {
      return installed = (await PackageInfo.fromPlatform()).version;
    } catch (_) {
      return '';
    }
  }

  /// Trả về bản mới nếu có, null nếu đang dùng bản mới nhất hoặc không kiểm tra được.
  static Future<AppUpdate?> check() async {
    if (!supported) return null;
    try {
      final res = await http.get(
        Uri.parse('https://api.github.com/repos/$_repo/releases/latest'),
        headers: {'Accept': 'application/vnd.github+json', 'User-Agent': 'lich-trinh-app'},
      ).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      final j = jsonDecode(res.body) as Map<String, dynamic>;
      final latest = (j['tag_name'] as String? ?? '').replaceFirst(RegExp('^v'), '');
      final current = await currentVersion();
      if (latest.isEmpty || current.isEmpty || compareVersions(latest, current) <= 0) return null;
      final assets = (j['assets'] as List? ?? const []).cast<Map<String, dynamic>>();
      final apk = assets.where((a) => (a['name'] as String? ?? '').endsWith('.apk')).firstOrNull;
      return AppUpdate(
        version: latest,
        notes: (j['body'] as String? ?? '').trim(),
        downloadUrl: apk?['browser_download_url'] as String? ?? latestApk,
      );
    } catch (e) {
      debugPrint('Update check failed: $e');
      return null;
    }
  }
}

/// So sánh "1.10.0" với "1.9.2": >0 nếu [a] mới hơn.
int compareVersions(String a, String b) {
  List<int> parts(String v) => [for (final p in v.split('+').first.split('.')) int.tryParse(p) ?? 0];
  final x = parts(a), y = parts(b);
  for (var i = 0; i < 3; i++) {
    final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
    if (d != 0) return d;
  }
  return 0;
}
