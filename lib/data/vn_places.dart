import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/place.dart';
import 'photos.dart';
import 'price_estimate.dart';
import 'sample_places.dart';

/// Một điểm đến chính (thành phố / vùng du lịch).
class Hub {
  const Hub({required this.name, required this.region, required this.lat, required this.lng});

  final String name;

  /// north | central | south
  final String region;
  final double lat;
  final double lng;
}

/// Dữ liệu du lịch cả nước: 33 địa điểm nhập tay (Đà Lạt, Hội An, có quán ăn
/// & địa chỉ cụ thể) + địa danh lấy từ Wikidata (tool/build_places.ps1).
class VnData {
  const VnData({required this.hubs, required this.places});

  final List<Hub> hubs;
  final List<Place> places;

  /// Điểm đến có ít nhất 1 địa điểm, theo thứ tự Bắc → Trung → Nam.
  List<String> get cities {
    final used = {for (final p in places) p.city};
    return [for (final h in hubs) if (used.contains(h.name)) h.name];
  }

  String regionOf(String city) =>
      hubs.where((h) => h.name == city).firstOrNull?.region ?? 'central';
}

/// Giờ mở cửa và thời gian tham quan mặc định để XẾP LỊCH khi chưa có số liệu
/// thật; app vẫn ghi "chưa có thông tin" cho người dùng.
(int open, int close, int duration) _defaults(String category) => switch (category) {
      'nature' => (360, 1080, 120),
      'relax' => (360, 1080, 150),
      'adventure' => (420, 1020, 150),
      'shopping' => (420, 1200, 60),
      _ => (450, 1050, 75),
    };

VnData? _cache;

Future<VnData> loadVnData({AssetBundle? bundle}) async {
  if (_cache != null) return _cache!;
  // Tự giải mã thay vì loadString(): file > 50KB sẽ bị đẩy sang isolate khác,
  // không chạy được trong môi trường test.
  final bytes = await (bundle ?? rootBundle).load('assets/data/places_vn.json');
  final raw = utf8.decode(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes));
  final j = jsonDecode(raw) as Map<String, dynamic>;
  final hubs = [
    for (final h in (j['hubs'] as List).cast<Map<String, dynamic>>())
      Hub(
        name: h['name'] as String,
        region: h['region'] as String,
        lat: (h['lat'] as num).toDouble(),
        lng: (h['lng'] as num).toDouble(),
      ),
  ];
  final photos = <PhotoCredit>[];
  final places = <Place>[...samplePlaces];
  for (final p in (j['places'] as List).cast<Map<String, dynamic>>()) {
    // Wikidata "museum" hiển thị trong nhóm Văn hoá - lịch sử.
    final category = p['category'] == 'museum' ? 'culture' : p['category'] as String;
    final (open, close, duration) = _defaults(p['category'] as String);
    final id = p['id'] as String;
    places.add(Place(
      id: id,
      name: p['name'] as String,
      city: p['city'] as String,
      category: category,
      description: (p['description'] as String?) ?? '',
      lat: (p['lat'] as num).toDouble(),
      lng: (p['lng'] as num).toDouble(),
      openMinute: open,
      closeMinute: close,
      durationMinutes: duration,
      popularity: p['popularity'] as int? ?? 0,
      costKnown: false,
      hoursKnown: false,
      wikidata: p['wikidata'] as String?,
    ));
    final ph = p['photo'] as Map<String, dynamic>?;
    if (ph != null && ph['url'] != null) {
      photos.add(PhotoCredit(
        id: id,
        author: ph['author'] as String? ?? '',
        license: ph['license'] as String? ?? '',
        licenseUrl: ph['licenseUrl'] as String?,
        source: ph['source'] as String? ?? '',
        // Bỏ tham số theo dõi utm_* mà Commons gắn vào link ảnh.
        url: (ph['url'] as String).split('?utm_').first,
      ));
    }
  }
  photos.addAll(await _loadOsm(bundle ?? rootBundle, places));
  registerRemotePhotos(photos);
  return _cache = VnData(hubs: hubs, places: places);
}

/// Giờ mở cửa mặc định để XẾP LỊCH khi OpenStreetMap không ghi giờ.
(int open, int close) _osmDefaultHours(String category) => switch (category) {
      'food' => (390, 1290),
      'cafe' => (420, 1320),
      'shopping' => (360, 1080),
      _ => (300, 1260),
    };

/// Đọc khoảng giờ đầu tiên trong chuỗi opening_hours của OSM ("Mo-Su 06:00-22:00").
/// Cú pháp phức tạp hơn (nhiều khung giờ, ngày nghỉ) chỉ lấy khung đầu để xếp lịch;
/// app vẫn hiển thị nguyên văn cho người dùng.
(int, int)? parseOsmHours(String? s) {
  if (s == null || s.trim().isEmpty) return null;
  if (s.trim() == '24/7') return (0, 24 * 60);
  final m = RegExp(r'(\d{1,2}):(\d{2})\s*-\s*(\d{1,2}):(\d{2})').firstMatch(s);
  if (m == null) return null;
  final open = int.parse(m[1]!) * 60 + int.parse(m[2]!);
  var close = int.parse(m[3]!) * 60 + int.parse(m[4]!);
  if (close <= open) close = 24 * 60; // đóng cửa sau nửa đêm
  if (open >= 24 * 60) return null;
  return (open, close.clamp(open + 15, 24 * 60));
}

Future<List<PhotoCredit>> _loadOsm(AssetBundle bundle, List<Place> places) async {
  final ByteData bytes;
  try {
    bytes = await bundle.load('assets/data/places_osm.json');
  } catch (_) {
    return const []; // chưa sinh dữ liệu OSM
  }
  final j = jsonDecode(utf8.decode(bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes)))
      as Map<String, dynamic>;
  final photos = <PhotoCredit>[];
  for (final p in (j['places'] as List).cast<Map<String, dynamic>>()) {
    final id = p['id'] as String;
    final cuisine = p['cuisine'] as String?;
    var category = p['category'] as String;
    // OSM đôi khi gắn amenity=cafe cho quán nướng / hải sản: đưa về mục ăn uống.
    if (category == 'cafe' && (isMealCuisine(cuisine) || looksLikeMealPlace(p['name'] as String))) category = 'food';
    // Dịch vụ cưới, phòng trọ, quán net, địa chỉ bị ghi thành tên: không phải nơi ăn uống.
    if ((category == 'food' || category == 'cafe') && isNotAFoodPlace(p['name'] as String)) continue;
    final hoursText = p['opening_hours'] as String?;
    final parsed = parseOsmHours(hoursText);
    final (open, close) = parsed ?? _osmDefaultHours(category);
    final price = estimatePrice(category: category, name: p['name'] as String, cuisine: cuisine, city: p['city'] as String);
    places.add(Place(
      id: id,
      name: p['name'] as String,
      city: p['city'] as String,
      category: category,
      lat: (p['lat'] as num).toDouble(),
      lng: (p['lng'] as num).toDouble(),
      address: p['address'] as String?,
      openMinute: open,
      closeMinute: close,
      durationMinutes: category == 'park' ? 60 : 50,
      // Giá ước tính theo loại quán / món / thành phố (ghi rõ "ước tính" khi hiển thị).
      cost: price == null ? 0 : (price.min + price.max) ~/ 2,
      costKnown: price != null,
      priceMin: price?.min,
      priceMax: price?.max,
      hoursKnown: parsed != null,
      cuisine: cuisine,
      openingHoursText: hoursText,
      phone: p['phone'] as String?,
      website: p['website'] as String?,
      source: p['osm'] as String?,
    ));
  }
  // Quán / chợ / công viên từ OSM không có ảnh riêng: app vẽ ô minh hoạ (PlaceArt)
  // thay vì lấy ảnh của nơi khác.
  return photos;
}

final _mealCuisine = RegExp(
    r'seafood|grill|bbq|barbecue|vietnamese|noodle|pho\b|rice|hotpot|steak|pizza|burger|chicken|regional|asian|chinese|korean|japanese|thai|indian|italian|french|western|international|vegetarian|vegan|buffet|fish',
    caseSensitive: false);
final _drinkCuisine = RegExp(r'coffee|tea|juice|bubble|dessert|ice_cream|cake|smoothie', caseSensitive: false);

/// Món chính (cơm, bún, nướng, hải sản…) chứ không phải đồ uống / ăn vặt.
bool isMealCuisine(String? cuisine) =>
    cuisine != null && _mealCuisine.hasMatch(cuisine) && !_drinkCuisine.hasMatch(cuisine);
