import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/data/price_estimate.dart';

void main() {
  test('Ước tính giá theo loại quán và món', () {
    final pho = estimatePrice(category: 'food', name: 'Phở Thìn', cuisine: 'vietnamese', city: 'Huế')!;
    expect(pho.min, lessThan(60000));
    final seafood = estimatePrice(category: 'food', name: 'Hải sản Năm Đảng', cuisine: null, city: 'Huế')!;
    expect(seafood.min, greaterThan(pho.max));
    final cafe = estimatePrice(category: 'cafe', name: 'Quán cà phê Tùng', cuisine: 'coffee_shop', city: 'Đà Lạt')!;
    expect(cafe.max, lessThanOrEqualTo(70000)); // "quán" / "cá" không kéo sang giá món chính
  });

  test('Thành phố du lịch lớn đắt hơn một chút; chợ, công viên miễn phí vào cửa', () {
    final hue = estimatePrice(category: 'food', name: 'Bún bò', cuisine: null, city: 'Huế')!;
    final hcm = estimatePrice(category: 'food', name: 'Bún bò', cuisine: null, city: 'TP. Hồ Chí Minh')!;
    expect(hcm.max, greaterThan(hue.max));
    expect(estimatePrice(category: 'park', name: 'Công viên', city: 'Huế'), (min: 0, max: 0));
    expect(estimatePrice(category: 'culture', name: 'Đại Nội', city: 'Huế'), isNull);
  });
}
