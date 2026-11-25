import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/data/photos.dart';
import 'package:travel_planner/data/sample_places.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Mọi ảnh địa điểm có trong gói tài nguyên và giải mã được', () async {
    for (final p in placePhotoList) {
      final data = await rootBundle.load(p.asset);
      expect(data.lengthInBytes, greaterThan(10000), reason: p.asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      expect(frame.image.width, greaterThanOrEqualTo(600), reason: p.asset);
    }
  });

  test('Mỗi ảnh đều ghi tác giả, giấy phép tự do và link trang gốc', () {
    for (final p in placePhotoList) {
      expect(p.author, isNotEmpty, reason: p.id);
      expect(p.license, matches(RegExp(r'CC|Public domain', caseSensitive: false)), reason: p.id);
      expect(p.source, startsWith('https://commons.wikimedia.org/'), reason: p.id);
    }
  });

  test('Ảnh gắn đúng với địa điểm có thật trong dữ liệu', () {
    final ids = {for (final p in samplePlaces) p.id};
    for (final p in placePhotoList) {
      if (p.id.startsWith('city-')) continue; // ảnh toàn cảnh thành phố
      expect(ids, contains(p.id));
    }
    // Ảnh món ăn / quán cà phê được đánh dấu là ảnh minh hoạ, trừ ảnh chụp đúng
    // sản phẩm của quán (Bánh mì Phượng: túi giấy in tên quán).
    const realShopPhotos = {'ha-banh-mi-phuong'};
    for (final place in samplePlaces.where((p) => (p.isFood || p.category == 'cafe') && !realShopPhotos.contains(p.id))) {
      final photo = photoFor(place.id);
      if (photo != null) expect(photo.illustrative, isTrue, reason: place.id);
    }
  });
}
