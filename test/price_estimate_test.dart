import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/data/price_estimate.dart';

PriceRange _e(String name, {String category = 'food', String? cuisine, String city = 'Huế'}) =>
    estimatePrice(category: category, name: name, cuisine: cuisine, city: city)!;

void main() {
  test('Ước tính giá theo loại quán và món', () {
    final pho = _e('Phở Thìn', cuisine: 'vietnamese');
    expect(pho.max, lessThanOrEqualTo(70000));
    expect(_e('Hải sản Năm Đảng').min, greaterThan(pho.max));
    final cafe = _e('Quán cà phê Tùng', category: 'cafe', cuisine: 'coffee_shop', city: 'Đà Lạt');
    expect(cafe.max, lessThanOrEqualTo(70000)); // "quán" / "cá" không kéo sang giá món chính
  });

  test('Các ca sai trước đây trong dữ liệu thật', () {
    // Buffet liệt kê cả "dessert" trong cuisine: vẫn là giá buffet, không phải giá chè.
    final buffet = _e('King BBQ Buffet 20 Hai Bà Trưng',
        cuisine: 'korean;buffet;grill;hotpot;vietnamese;salad;meat;barbecue;dessert', city: 'Hà Nội');
    expect(buffet.min, greaterThanOrEqualTo(150000));
    // Nem nướng / thịt nướng là món bình dân, không phải quán nướng.
    expect(_e('Nem Nướng Thanh Loan', cuisine: 'vietnamese').max, lessThanOrEqualTo(80000));
    expect(_e('Ram thit nuong duoi cong').max, lessThanOrEqualTo(80000));
    // Giá ghi trong tên quán.
    final named = _e('Thùy Lâm (com, pho, bun 30k)');
    expect(named.min, lessThanOrEqualTo(30000));
    expect(named.max, lessThanOrEqualTo(45000));
    // Quán ốc rẻ hơn nhà hàng hải sản.
    expect(_e('Luân Ôc Dao', cuisine: 'seafood').max, lessThan(_e('Nhà Hàng Hải Sản S.A.M').max));
    // Quán liệt kê đủ thứ món (phục vụ khách du lịch).
    final tourist = _e('Trung Tuyet Restaurant', cuisine: 'pancake;pizza;diner;breakfast;coffee_shop;fish;chicken');
    expect(tourist.min, greaterThanOrEqualTo(60000));
    // Mì cay kiểu Hàn: giá quán mì, không phải nhà hàng Hàn.
    expect(_e('Mì Cay SEOUL Pleiku', cuisine: 'korean').max, lessThanOrEqualTo(80000));
    // Trà sữa có cuisine "fine_dining" (dữ liệu sai): tên quán thắng.
    expect(_e('Trà Sữa Giấy', category: 'cafe', cuisine: 'fine_dining').max, lessThanOrEqualTo(70000));
  });

  test('Thành phố du lịch lớn đắt hơn một chút; chợ, công viên miễn phí vào cửa', () {
    expect(_e('Bún bò', city: 'TP. Hồ Chí Minh').max, greaterThan(_e('Bún bò').max));
    expect(estimatePrice(category: 'park', name: 'Công viên', city: 'Huế'), (min: 0, max: 0));
    expect(estimatePrice(category: 'culture', name: 'Đại Nội', city: 'Huế'), isNull);
  });

  test('Lọc chỗ không phải quán ăn, nhận ra quán ăn bị gắn nhãn cà phê', () {
    expect(isNotAFoodPlace('Nhà hàng tiệc cưới Happy Land'), isTrue);
    expect(isNotAFoodPlace('Anh Thư wedding decoration'), isTrue);
    expect(isNotAFoodPlace('Số 57, Đường, Nguyễn Viết Xuân, Hưng Dũng'), isTrue);
    expect(isNotAFoodPlace('Virus cybercafe'), isTrue);
    expect(isNotAFoodPlace('Phở Bò A Lủ'), isFalse);
    expect(looksLikeMealPlace('Cơm Sườn 1991'), isTrue);
    expect(looksLikeMealPlace('Ốc Cô Quyền'), isTrue);
    expect(looksLikeMealPlace('Cà phê Rin'), isFalse);
  });
}
