import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Vị trí hiện tại của người dùng (GPS độ chính xác cao), dùng để gợi ý nơi gần.
class LocationService {
  LocationService._();

  /// Vị trí gần nhất đã lấy được trong phiên này.
  static final current = ValueNotifier<({double lat, double lng})?>(null);

  /// Hỏi quyền vị trí (nếu chưa hỏi). Trả về true khi được phép.
  static Future<bool> requestPermission() async {
    try {
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      return p == LocationPermission.always || p == LocationPermission.whileInUse;
    } catch (e) {
      debugPrint('Location permission failed: $e');
      return false;
    }
  }

  /// Lấy vị trí nếu đã có quyền (không tự hỏi quyền). Lỗi / tắt GPS thì trả null.
  static Future<({double lat, double lng})?> refresh() async {
    try {
      final p = await Geolocator.checkPermission();
      if (p != LocationPermission.always && p != LocationPermission.whileInUse) return null;
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) current.value = (lat: last.latitude, lng: last.longitude);
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)),
      );
      return current.value = (lat: pos.latitude, lng: pos.longitude);
    } catch (e) {
      debugPrint('Location unavailable: $e');
      return current.value;
    }
  }
}

/// Khoảng cách đường chim bay (km).
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  double rad(double d) => d * pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = sin(dLat / 2) * sin(dLat / 2) + cos(rad(lat1)) * cos(rad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
  return 2 * r * asin(sqrt(a));
}
