import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/services/maps.dart';

void main() {
  test('Link chỉ đường tới một điểm', () {
    final uri = GoogleMaps.directionsTo('Chùa Cầu, Hội An');
    expect(uri.host, 'www.google.com');
    expect(uri.path, '/maps/dir/');
    expect(uri.queryParameters['api'], '1');
    expect(uri.queryParameters['destination'], 'Chùa Cầu, Hội An');
  });

  test('Lộ trình cả ngày: điểm cuối là đích, các điểm trước là waypoints theo thứ tự', () {
    final uri = GoogleMaps.route(['A, Hội An', 'B, Hội An', 'C, Hội An']);
    expect(uri.queryParameters['destination'], 'C, Hội An');
    expect(uri.queryParameters['waypoints'], 'A, Hội An|B, Hội An');
  });

  test('Không vượt quá giới hạn 9 waypoints của Google Maps', () {
    final uri = GoogleMaps.route([for (var i = 0; i < 15; i++) 'P$i']);
    expect(uri.queryParameters['waypoints']!.split('|').length, GoogleMaps.maxWaypoints);
    expect(uri.queryParameters['destination'], 'P14');
  });
}
