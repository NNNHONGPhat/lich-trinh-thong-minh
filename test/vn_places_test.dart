import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/data/photos.dart';
import 'package:travel_planner/data/vn_places.dart';
import 'package:travel_planner/models/plan.dart';
import 'package:travel_planner/models/routine.dart';
import 'package:travel_planner/models/trip_prefs.dart';
import 'package:travel_planner/services/habit_learner.dart';
import 'package:travel_planner/services/travel_recommender.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Dữ liệu phủ cả nước: Bắc, Trung, Nam với các điểm đến lớn', () async {
    final vn = await loadVnData();
    expect(vn.cities.length, greaterThanOrEqualTo(30));
    for (final r in ['north', 'central', 'south']) {
      expect(vn.cities.where((c) => vn.regionOf(c) == r), isNotEmpty, reason: r);
    }
    for (final c in ['Hà Nội', 'Huế', 'Đà Nẵng', 'TP. Hồ Chí Minh', 'Hạ Long', 'Sa Pa', 'Phú Quốc', 'Đà Lạt', 'Hội An']) {
      expect(vn.cities, contains(c));
    }
    final names = vn.places.map((p) => p.name).toSet();
    expect(names, containsAll(['Văn Miếu – Quốc Tử Giám', 'Hoàng thành Huế', 'Vịnh Hạ Long', 'Fansipan']));
  });

  test('Địa danh Wikidata: có ảnh ghi nguồn, không bịa giá / giờ / đánh giá', () async {
    final vn = await loadVnData();
    final wiki = vn.places.where((p) => p.id.startsWith('wd-')).toList();
    expect(wiki.length, greaterThan(100));
    for (final p in wiki) {
      expect(p.costKnown, isFalse, reason: p.name);
      expect(p.hoursKnown, isFalse, reason: p.name);
      expect(p.rating, isNull, reason: p.name);
      expect(p.wikidata, startsWith('https://www.wikidata.org/wiki/Q'));
      final photo = photoFor(p.id);
      expect(photo, isNotNull, reason: p.name);
      final host = Uri.parse(photo!.url!).host;
      expect(host.endsWith('wikimedia.org'), isTrue, reason: photo.url);
      expect(photo.url, isNot(contains('utm_')));
      expect(photo.license, matches(RegExp(r'CC|Public domain|PD', caseSensitive: false)));
    }
  });

  test('Không trùng địa điểm giữa dữ liệu nhập tay và Wikidata', () async {
    final vn = await loadVnData();
    final ids = vn.places.map((p) => p.id).toList();
    expect(ids.toSet().length, ids.length);
    final dalat = vn.places.where((p) => p.city == 'Đà Lạt').map((p) => p.name.toLowerCase()).toList();
    expect(dalat.toSet().length, dalat.length);
  });

  test('Lên lịch trình 2 ngày ở Huế từ dữ liệu cả nước', () async {
    final vn = await loadVnData();
    final hue = vn.places.where((p) => p.city == 'Huế').toList();
    final plan = TravelRecommender(
      routine: const Routine(),
      prefs: const TripPrefs(interests: {'culture', 'nature'}),
      learner: HabitLearner([]),
    ).buildTrip(title: 't', city: 'Huế', startDate: DateTime(2026, 12, 1), days: 2, places: hue);
    final stops = plan.items.where((i) => i.kind == ItemKind.activity).toList();
    expect(stops.length, greaterThanOrEqualTo(4));
    // Không giá nào được coi là đã xác minh; địa danh Wikidata vẫn "chưa có giá" (không hiện "Miễn phí").
    expect(stops.every((i) => !i.priceVerified), isTrue);
    expect(stops.where((i) => i.refId?.startsWith('wd-') ?? false).every((i) => !i.costKnown), isTrue);
  });

  test('Quán ăn, cà phê, chợ, công viên (OpenStreetMap) có ở hầu hết điểm đến', () async {
    final vn = await loadVnData();
    final osm = vn.places.where((p) => p.fromOsm).toList();
    expect(osm.length, greaterThan(300));
    Set<String> citiesWith(String cat) => {for (final p in osm) if (p.category == cat) p.city};
    expect(citiesWith('food').length, greaterThanOrEqualTo(25));
    expect(citiesWith('cafe').length, greaterThanOrEqualTo(20));
    expect(citiesWith('park'), isNotEmpty);
    expect(citiesWith('shopping'), isNotEmpty);
    for (final c in ['Hà Nội', 'Huế', 'Đà Nẵng', 'TP. Hồ Chí Minh', 'Nha Trang']) {
      expect(osm.any((p) => p.city == c && p.isFood), isTrue, reason: c);
    }
  });

  test('Dữ liệu OSM: ghi nguồn, không mượn ảnh nơi khác, không bịa giá, không có chuỗi lớn', () async {
    final vn = await loadVnData();
    final chain = RegExp(r'highlands|starbucks|kfc|lotteria|jollibee|phúc long|circle k|the coffee house', caseSensitive: false);
    for (final p in vn.places.where((p) => p.fromOsm)) {
      expect(p.source, startsWith('https://www.openstreetmap.org/'), reason: p.name);
      // Không có giá niêm yết: chỉ có khoảng giá ước tính theo loại quán, không bao giờ là 'đã xác minh'.
      expect(p.isVerified, isFalse, reason: p.name);
      if (p.costKnown) expect(p.priceEstimated, isTrue, reason: p.name);
      expect(p.rating, isNull, reason: p.name);
      expect(chain.hasMatch(p.name), isFalse, reason: p.name);
      expect(photoFor(p.id), isNull, reason: p.name);
      if (p.category == 'cafe') expect(isMealCuisine(p.cuisine), isFalse, reason: p.name);
    }
  });
}
