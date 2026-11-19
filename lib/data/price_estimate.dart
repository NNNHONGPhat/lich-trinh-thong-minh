import '../utils/text.dart';

/// Khoảng giá ước tính mỗi người (VND) cho quán / chợ / công viên chưa có giá thật.
///
/// Dựa trên mặt bằng giá phổ biến ở Việt Nam theo loại quán và món, nhân hệ số theo
/// thành phố. Thứ tự ưu tiên:
///   1. Giá ghi ngay trong tên quán ("cơm, phở 30k").
///   2. TÊN quán (tín hiệu rõ nhất: "Bún chả…", "Buffet…", "Nhà hàng hải sản…").
///   3. Quán liệt kê rất nhiều loại món (nhà hàng phục vụ khách du lịch).
///   4. Thẻ "cuisine" của OpenStreetMap.
/// App luôn ghi rõ "ước tính"; giá thật xem trên Google Maps / tại quán.
typedef PriceRange = ({int min, int max});

/// Thành phố du lịch lớn: giá thường cao hơn mặt bằng chung ~20%.
const _pricey = {'Hà Nội', 'TP. Hồ Chí Minh', 'Đà Nẵng', 'Nha Trang', 'Phú Quốc', 'Hạ Long', 'Vũng Tàu', 'Sa Pa', 'Côn Đảo'};

const _drinkRules = <(String, PriceRange)>[
  (r'tra sua|bubble|milk tea|tran chau', (min: 30000, max: 60000)),
  (r'\bche\b|\bkem\b|ice.?cream|gelato|yogurt|sua chua|dessert|bingsu|banh flan|panna', (min: 20000, max: 45000)),
  (r'sinh to|juice|nuoc ep|smoothie|tra chanh', (min: 20000, max: 45000)),
  (r'bakery|tiem banh|\bcake\b|banh ngot|bread', (min: 20000, max: 60000)),
  (r'specialty|roastery|espresso|barista', (min: 40000, max: 80000)),
  (r'\bbia\b|\bbeer\b|\bpub\b|\bbar\b|lounge|wine|cocktail', (min: 80000, max: 200000)),
];

const _foodRules = <(String, PriceRange)>[
  (r'buffet|kichi|dookki|king bbq', (min: 150000, max: 400000)),
  (r'fine.?dining|steak|bit tet|beefsteak|sky bar|rooftop', (min: 250000, max: 600000)),
  // Món Việt bình dân: đặt TRƯỚC "nướng" để "nem nướng", "thịt nướng" không bị tính như quán nướng.
  (r'banh mi|sandwich|kimbap|xoi\b|banh bao', (min: 15000, max: 40000)),
  (r'nem nuong|thit nuong|ram thit|pho nuong|banh xeo|banh khot|banh can|banh cuon|banh uot|banh canh|banh tam|banh ep|banh trang|bun cha|bun dau|bun rieu|bun bo|bun ca|bun moc|bun mam|\bbun\b|\bpho\b|hu tieu|hu tiu|mi quang|\bmien\b|\bmi\b|noodle|\bchao\b|com tam|com ga|com suon|com chien|com rang|op la|an vat|breakfast|hoanh thanh', (min: 30000, max: 70000)),
  (r'com nieu|com lu|com que', (min: 70000, max: 150000)),
  (r'\boc\b', (min: 80000, max: 180000)),
  (r'hai san|seafood|\bfish\b|\bcua\b|\bghe\b|\btom\b|bach tuoc', (min: 150000, max: 350000)),
  (r'\blau\b|hotpot|quan nuong|tiem nuong|vuon nuong|\bnuong\b|grill|bbq|barbecue', (min: 120000, max: 280000)),
  (r'\bde\b|be thui|bo to|bo song|ngan|\bvit\b|\bga chi\b', (min: 100000, max: 250000)),
  (r'japanese|nhat ban|sushi|ramen|korean|han quoc|italian|french|\bphap\b|western|european|international|indian|mexican|taco|tapas|thai|indonesian|russian|fusion', (min: 120000, max: 300000)),
  (r'pizza|burger|chicken|ga ran|fast.?food|fried', (min: 60000, max: 150000)),
  (r'chinese|dim ?sum|trung quoc', (min: 80000, max: 200000)),
  (r'\bchay\b|vegetarian|vegan', (min: 35000, max: 90000)),
  (r'nha hang|restaurant|restaraunt|resturant|bistro|kitchen|eatery|bep\b', (min: 90000, max: 220000)),
  (r'\bcom\b|rice|vietnamese|regional|local|asian|oriental|diner|\bquan\b|deli', (min: 40000, max: 90000)),
];

const _coffee = (min: 25000, max: 60000);
final _priceInName = RegExp(r'(\d{2,3})\s?k\b');

/// Ước tính giá cho một địa điểm OSM. Chợ, công viên: miễn phí vào cửa.
PriceRange? estimatePrice({required String category, required String name, String? cuisine, required String city}) {
  if (category == 'park' || category == 'shopping') return (min: 0, max: 0);
  if (category != 'food' && category != 'cafe') return null;

  final n = ' ${foldVietnamese(name)} ';
  final tags = [for (final t in (cuisine ?? '').split(';')) if (t.trim().isNotEmpty) t.trim()];
  final c = ' ${foldVietnamese(tags.join(' ').replaceAll('_', ' '))} ';
  final rules = category == 'cafe' ? _drinkRules : [..._drinkRules, ..._foodRules];

  PriceRange? match(String hay) {
    for (final (pattern, r) in rules) {
      if (RegExp(pattern).hasMatch(hay)) return r;
    }
    return null;
  }

  PriceRange? range;
  final inName = _priceInName.firstMatch(n);
  if (inName != null) {
    final v = int.parse(inName[1]!) * 1000;
    return (min: (v * 0.8 / 5000).round() * 5000, max: (v * 1.4 / 5000).round() * 5000);
  }
  range = match(n);
  // Quán liệt kê rất nhiều loại món: thường là nhà hàng phục vụ khách du lịch.
  if (range == null && tags.length >= 5) {
    range = category == 'cafe' ? (min: 40000, max: 90000) : (min: 90000, max: 220000);
  }
  range ??= match(c);
  range ??= category == 'cafe' ? _coffee : (min: 50000, max: 120000);
  if (!_pricey.contains(city)) return range;
  int up(int v) => (v * 1.2 / 5000).round() * 5000;
  return (min: up(range.min), max: up(range.max));
}

final _notAPlace = RegExp(
  r'tiec cuoi|wedding|decoration|trang tri|phong tro|cybercafe|visa|^\s*so \d|internet',
);

/// Tên không phải quán ăn / cà phê (dịch vụ cưới, phòng trọ, quán net, địa chỉ…) -> bỏ qua.
bool isNotAFoodPlace(String name) => _notAPlace.hasMatch(foldVietnamese(name));

final _mealName = RegExp(
  r'\bcom\b|quan com|nha hang|restaurant|restaraunt|\boc\b|pizza|grill|bbq|an vat|hai san|top food|\bpho\b|\bbun\b',
);

/// Quán gắn nhãn "cà phê" nhưng tên cho thấy là quán ăn ("Cơm Sườn 1991", "Ốc Cô Quyền").
bool looksLikeMealPlace(String name) => _mealName.hasMatch(foldVietnamese(name));

/// "30–60K" cho hiển thị ngắn.
String priceRangeShort(PriceRange r) => r.max == 0 ? '0' : '${r.min ~/ 1000}–${r.max ~/ 1000}K';
