class Place {
  const Place({
    required this.id,
    required this.name,
    required this.city,
    required this.category,
    required this.lat,
    required this.lng,
    this.description = '',
    this.address,
    this.openMinute = 0,
    this.closeMinute = 24 * 60,
    this.durationMinutes = 60,
    this.cost = 0,
    this.rating,
    this.popularity = 0,
    this.costKnown = true,
    this.hoursKnown = true,
    this.wikidata,
    this.cuisine,
    this.openingHoursText,
    this.phone,
    this.website,
    this.source,
    this.verifiedAt,
    this.priceMin,
    this.priceMax,
  });

  /// Khoảng giá ước tính mỗi người (VND) cho quán / chợ chưa có giá thật
  /// (theo loại quán, món và thành phố). Khi có, [cost] là giá giữa khoảng.
  final int? priceMin;
  final int? priceMax;

  /// Giá là ước tính theo loại quán (không phải giá niêm yết).
  bool get priceEstimated => priceMin != null;

  final String id;
  final String name;
  final String city;
  final String category;
  final String description;

  /// Địa chỉ đã xác minh. Null = chưa có, app để Google Maps tự tìm theo tên.
  final String? address;

  /// Toạ độ chỉ dùng để ước tính thời gian di chuyển giữa các điểm.
  final double lat;
  final double lng;
  final int openMinute;
  final int closeMinute;

  /// Thời gian tham quan gợi ý.
  final int durationMinutes;

  /// Chi phí mỗi người (VND). Chỉ coi là chính xác khi [isVerified].
  final int cost;
  /// Điểm đánh giá tham khảo; null = chưa có (địa danh lấy từ Wikidata).
  final double? rating;

  /// Độ nổi tiếng: số bài Wikipedia viết về địa danh (Wikidata sitelinks).
  final int popularity;

  /// false = chưa có thông tin giá / giờ mở cửa (app ghi rõ, không tự bịa).
  final bool costKnown;
  final bool hoursKnown;

  /// Trang Wikidata của địa danh (nguồn dữ liệu).
  final String? wikidata;

  /// Loại món theo OpenStreetMap (vd. "vietnamese;noodle").
  final String? cuisine;

  /// Giờ mở cửa gốc theo OpenStreetMap (vd. "Mo-Su 06:00-22:00").
  final String? openingHoursText;
  final String? phone;
  final String? website;

  /// Địa điểm lấy từ OpenStreetMap (cần ghi nguồn © OpenStreetMap contributors).
  bool get fromOsm => id.startsWith('osm-');

  /// Nguồn của giá / giờ mở cửa (vd. website chính thức của điểm tham quan).
  final String? source;

  /// Ngày người quản trị kiểm tra lại thông tin. Null = dữ liệu ước tính.
  final DateTime? verifiedAt;

  bool get isFood => category == 'food';
  bool get isVerified => verifiedAt != null;

  /// Điểm để sắp xếp (0..1): theo đánh giá nếu có, không thì theo độ nổi tiếng.
  double get rank => rating != null
      ? ((rating! - 3.5) / 1.5).clamp(0.0, 1.0)
      : (popularity / 40).clamp(0.0, 1.0);

  /// Chuỗi để Google Maps tìm đúng địa điểm thật.
  String get mapsQuery => address != null ? '$name, $address' : '$name, $city';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'city': city,
        'category': category,
        'description': description,
        'address': address,
        'lat': lat,
        'lng': lng,
        'open_minute': openMinute,
        'close_minute': closeMinute,
        'duration_minutes': durationMinutes,
        'cost': cost,
        'rating': rating,
        'popularity': popularity,
        'cost_known': costKnown,
        'hours_known': hoursKnown,
        'wikidata': wikidata,
        'cuisine': cuisine,
        'opening_hours_text': openingHoursText,
        'phone': phone,
        'website': website,
        'source': source,
        'verified_at': verifiedAt?.toIso8601String(),
      };

  factory Place.fromJson(Map<String, dynamic> j) => Place(
        id: j['id'].toString(),
        name: j['name'] as String,
        city: j['city'] as String,
        category: j['category'] as String,
        description: j['description'] as String? ?? '',
        address: j['address'] as String?,
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
        openMinute: j['open_minute'] as int? ?? 0,
        closeMinute: j['close_minute'] as int? ?? 24 * 60,
        durationMinutes: j['duration_minutes'] as int? ?? 60,
        cost: j['cost'] as int? ?? 0,
        rating: (j['rating'] as num?)?.toDouble(),
        popularity: j['popularity'] as int? ?? 0,
        costKnown: j['cost_known'] as bool? ?? true,
        hoursKnown: j['hours_known'] as bool? ?? true,
        wikidata: j['wikidata'] as String?,
        cuisine: j['cuisine'] as String?,
        openingHoursText: j['opening_hours_text'] as String?,
        phone: j['phone'] as String?,
        website: j['website'] as String?,
        source: j['source'] as String?,
        verifiedAt: j['verified_at'] == null ? null : DateTime.parse(j['verified_at'] as String),
      );
}
