import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/data/vn_places.dart';
import 'package:travel_planner/l10n/strings.dart';

void main() {
  group('Đọc giờ mở cửa OpenStreetMap', () {
    test('Khoảng giờ đơn giản', () {
      expect(parseOsmHours('Mo-Su 06:00-22:00'), (360, 1320));
      expect(parseOsmHours('07:30-21:00'), (450, 1260));
    });

    test('24/7 và đóng cửa sau nửa đêm', () {
      expect(parseOsmHours('24/7'), (0, 1440));
      expect(parseOsmHours('Mo-Su 18:00-02:00'), (1080, 1440));
    });

    test('Nhiều khung giờ: lấy khung đầu để xếp lịch', () {
      expect(parseOsmHours('Mo-Fr 06:00-10:00, 16:00-22:00; Sa-Su 06:00-22:00'), (360, 600));
    });

    test('Không đọc được thì trả null (app hiện nguyên văn)', () {
      expect(parseOsmHours(null), isNull);
      expect(parseOsmHours(''), isNull);
      expect(parseOsmHours('sunrise-sunset'), isNull);
    });
  });

  test('Dịch loại món từ OpenStreetMap', () {
    const s = S();
    expect(s.cuisine('vietnamese;noodle'), 'Món Việt, Phở, bún, mì');
    expect(s.cuisine('seafood'), 'Hải sản');
    expect(s.cuisine('coffee_shop'), 'Cà phê');
    expect(s.cuisine('some_new_food'), 'some new food');
  });
}
