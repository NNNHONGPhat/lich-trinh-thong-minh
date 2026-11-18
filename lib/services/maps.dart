import 'package:url_launcher/url_launcher.dart';

/// Mở Google Maps bằng Maps URLs chính thức (không cần API key):
/// https://developers.google.com/maps/documentation/urls/get-started
///
/// Trên điện thoại có cài Google Maps, link mở thẳng ứng dụng; nếu không,
/// mở trên trình duyệt. Dùng tên + thành phố để Google tự tìm đúng địa điểm
/// thật (địa chỉ, giờ mở cửa, đánh giá mới nhất).
abstract final class GoogleMaps {
  /// Google Maps chỉ nhận tối đa 9 điểm dừng giữa đường.
  static const maxWaypoints = 9;

  static Uri search(String query) =>
      Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': query});

  static Uri directionsTo(String destination) => Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': destination,
        'travelmode': 'driving',
      });

  /// Lộ trình đi qua lần lượt các điểm; điểm xuất phát là vị trí hiện tại.
  static Uri route(List<String> stops) {
    assert(stops.isNotEmpty);
    final waypoints = stops.sublist(0, stops.length - 1);
    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': stops.last,
      if (waypoints.isNotEmpty)
        'waypoints': waypoints.take(maxWaypoints).join('|'),
      'travelmode': 'driving',
    });
  }

  static Future<bool> open(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
}
