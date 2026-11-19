import '../utils/text.dart';

/// Khoảng giá ước tính mỗi người (VND) cho quán / chợ / công viên chưa có giá thật.
///
/// Dựa trên mặt bằng giá phổ biến ở Việt Nam theo loại quán và món (lấy từ tên quán
/// và thẻ "cuisine" của OpenStreetMap), nhân hệ số theo thành phố. App luôn ghi rõ
/// "ước tính"; giá thật xem trên Google Maps / tại quán.
typedef PriceRange = ({int min, int max});

/// Thành phố du lịch lớn: giá thường cao hơn mặt bằng chung ~20%.
const _pricey = {'Hà Nội', 'TP. Hồ Chí Minh', 'Đà Nẵng', 'Nha Trang', 'Phú Quốc', 'Hạ Long', 'Vũng Tàu', 'Sa Pa'};

// Thứ tự quan trọng: luật đầu tiên khớp được dùng.
const _rules = <(String, PriceRange)>[
  // Đồ uống, ăn vặt
  (r'tra sua|bubble|milk tea', (min: 30000, max: 60000)),
  (r'\bche\b|kem\b|ice.?cream|yogurt|sua chua|dessert|banh flan', (min: 20000, max: 45000)),
  (r'sinh to|juice|nuoc ep|smoothie', (min: 25000, max: 50000)),
  (r'bakery|tiem banh|\bcake\b|banh ngot', (min: 20000, max: 60000)),
  (r'\bbia\b|\bbeer\b|\bpub\b|\bbar\b|wine', (min: 80000, max: 200000)),
  // Ăn nhiều tiền hơn
  (r'buffet', (min: 200000, max: 450000)),
  (r'fine.?dining|steak|bit tet|beefsteak', (min: 250000, max: 600000)),
  (r'hai san|seafood|\boc\b|\bfish\b', (min: 150000, max: 350000)),
  (r'lau|hotpot|nuong|grill|bbq|barbecue', (min: 120000, max: 280000)),
  (r'japanese|nhat|sushi|ramen|korean|han quoc|italian|french|phap|western|international|indian|thai', (min: 120000, max: 300000)),
  (r'pizza|burger|chicken|ga ran|fast.?food', (min: 70000, max: 160000)),
  (r'chinese|dim sum|hoa', (min: 80000, max: 200000)),
  (r'chay|vegetarian|vegan', (min: 40000, max: 90000)),
  // Món Việt bình dân
  (r'banh mi|sandwich', (min: 20000, max: 40000)),
  (r'pho|bun|mien|mi\b|mi quang|hu tieu|noodle|chao|xoi|banh cuon|banh can|banh xeo|breakfast|com tam', (min: 35000, max: 70000)),
  (r'com|rice|vietnamese|regional|local|asian|oriental|diner|quan', (min: 40000, max: 90000)),
  // Cà phê
  (r'coffee|cafe|ca phe|tea\b|\btra\b', (min: 25000, max: 60000)),
];

/// Ước tính giá cho một địa điểm OSM. Chợ, công viên: miễn phí vào cửa.
PriceRange? estimatePrice({required String category, required String name, String? cuisine, required String city}) {
  if (category == 'park' || category == 'shopping') return (min: 0, max: 0);
  if (category != 'food' && category != 'cafe') return null;
  final hay = ' ${foldVietnamese('$name ${(cuisine ?? '').replaceAll(RegExp('[;_]'), ' ')}')} ';
  PriceRange? range;
  // Quán cà phê: chỉ xét đồ uống / ăn vặt, không để chữ "quán" hay "cá" kéo sang giá món chính.
  final rules = category == 'cafe' ? _rules.take(5) : _rules;
  for (final (pattern, r) in rules) {
    if (RegExp(pattern).hasMatch(hay)) {
      range = r;
      break;
    }
  }
  range ??= category == 'cafe' ? (min: 25000, max: 60000) : (min: 60000, max: 150000);
  if (!_pricey.contains(city)) return range;
  int up(int v) => (v * 1.2 / 5000).round() * 5000;
  return (min: up(range.min), max: up(range.max));
}

/// "30–60K" cho hiển thị ngắn.
String priceRangeShort(PriceRange r) =>
    r.max == 0 ? '0' : '${r.min ~/ 1000}–${r.max ~/ 1000}K';
