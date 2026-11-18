import '../models/place.dart';

/// Dữ liệu mẫu để chạy thử.
///
/// - Quán ăn / cà phê là quán CỤ THỂ, có địa chỉ đường phố tra cứu từ nhiều
///   nguồn (link trong `source`), để Google Maps chỉ đường tới đúng quán thay vì
///   một quán cùng tên gần vị trí người dùng.
/// - Điểm tham quan có tên riêng duy nhất nên Google Maps tìm đúng theo tên.
/// - GIÁ VÀ GIỜ MỞ CỬA VẪN LÀ ƯỚC TÍNH (`verifiedAt` = null): các nguồn không
///   thống nhất, app hiển thị nhãn "ước tính". Toạ độ chỉ để ước lượng thời
///   gian di chuyển.
/// Khi bảng `places` trên Supabase có dữ liệu thì app dùng dữ liệu đó.
const samplePlaces = <Place>[
  // ---------- Đà Lạt: tham quan ----------
  Place(id: 'dl-ho-xuan-huong', name: 'Hồ Xuân Hương', city: 'Đà Lạt', category: 'nature', lat: 11.9416, lng: 108.4419, openMinute: 300, closeMinute: 1380, durationMinutes: 60, cost: 0, rating: 4.5, description: 'Đi dạo, đạp vịt quanh hồ trung tâm'),
  Place(id: 'dl-cho', name: 'Chợ Đà Lạt', city: 'Đà Lạt', category: 'shopping', lat: 11.9430, lng: 108.4370, openMinute: 420, closeMinute: 1320, durationMinutes: 60, cost: 100000, rating: 4.2),
  Place(id: 'dl-cho-dem', name: 'Chợ đêm Đà Lạt', city: 'Đà Lạt', category: 'nightlife', lat: 11.9425, lng: 108.4375, openMinute: 1050, closeMinute: 1380, durationMinutes: 90, cost: 150000, rating: 4.3),
  Place(id: 'dl-truc-lam', name: 'Thiền viện Trúc Lâm', city: 'Đà Lạt', category: 'culture', lat: 11.9030, lng: 108.4370, openMinute: 420, closeMinute: 1020, durationMinutes: 90, cost: 0, rating: 4.6),
  Place(id: 'dl-tuyen-lam', name: 'Hồ Tuyền Lâm', city: 'Đà Lạt', category: 'nature', lat: 11.8990, lng: 108.4330, openMinute: 360, closeMinute: 1080, durationMinutes: 90, cost: 0, rating: 4.5),
  Place(id: 'dl-datanla', name: 'Thác Datanla', city: 'Đà Lạt', category: 'adventure', lat: 11.9010, lng: 108.4490, openMinute: 450, closeMinute: 1020, durationMinutes: 120, cost: 250000, rating: 4.4, description: 'Máng trượt xuyên rừng'),
  Place(id: 'dl-cau-dat', name: 'Đồi chè Cầu Đất', city: 'Đà Lạt', category: 'nature', lat: 11.8250, lng: 108.5550, openMinute: 420, closeMinute: 1020, durationMinutes: 120, cost: 0, rating: 4.6),
  Place(id: 'dl-ga', name: 'Ga Đà Lạt', city: 'Đà Lạt', category: 'culture', address: '1 Quang Trung, Đà Lạt', lat: 11.9418, lng: 108.4544, openMinute: 420, closeMinute: 1050, durationMinutes: 45, cost: 10000, rating: 4.3),
  Place(id: 'dl-dinh-3', name: 'Dinh Bảo Đại III', city: 'Đà Lạt', category: 'culture', address: '1 Triệu Việt Vương, Đà Lạt', lat: 11.9310, lng: 108.4290, openMinute: 450, closeMinute: 1050, durationMinutes: 60, cost: 40000, rating: 4.2),
  Place(id: 'dl-vuon-hoa', name: 'Vườn hoa thành phố Đà Lạt', city: 'Đà Lạt', category: 'nature', lat: 11.9500, lng: 108.4490, openMinute: 450, closeMinute: 1080, durationMinutes: 60, cost: 50000, rating: 4.3),
  Place(id: 'dl-nha-tho', name: 'Nhà thờ Con Gà', city: 'Đà Lạt', category: 'culture', address: '15 Trần Phú, Đà Lạt', lat: 11.9365, lng: 108.4390, openMinute: 300, closeMinute: 1080, durationMinutes: 30, cost: 0, rating: 4.4),
  Place(id: 'dl-cu-lan', name: 'Làng Cù Lần', city: 'Đà Lạt', category: 'adventure', lat: 12.0350, lng: 108.4650, openMinute: 420, closeMinute: 1020, durationMinutes: 150, cost: 150000, rating: 4.3),

  // ---------- Đà Lạt: ăn uống (quán cụ thể) ----------
  Place(id: 'dl-cafe-tung', name: 'Cà phê Tùng', city: 'Đà Lạt', category: 'cafe', address: '6 Khu Hòa Bình, Đà Lạt', lat: 11.9427, lng: 108.4372, openMinute: 450, closeMinute: 1320, durationMinutes: 60, cost: 40000, rating: 4.3, description: 'Quán cà phê xưa từ thập niên 1950', source: 'https://vinwonders.com/vi/wonderpedia/news/quan-ca-phe-dep-o-da-lat/'),
  Place(id: 'dl-banh-can-nha-chung', name: 'Bánh căn Nhà Chung', city: 'Đà Lạt', category: 'food', address: '13 Nhà Chung, Đà Lạt', lat: 11.9420, lng: 108.4355, openMinute: 840, closeMinute: 1260, durationMinutes: 45, cost: 40000, rating: 4.0, description: 'Theo một số nguồn chỉ mở từ 14h', source: 'https://mia.vn/cam-nang-du-lich/quan-banh-can-nha-chung-chi-co-trung-va-bot-nhung-nuoc-mam-nhung-lai-cuon-hut-la-ky-1336'),
  Place(id: 'dl-tao-ngo', name: 'Lẩu gà lá é Tao Ngộ', city: 'Đà Lạt', category: 'food', address: '10 Bis Đường 3 Tháng 4, Đà Lạt', lat: 11.9330, lng: 108.4520, openMinute: 600, closeMinute: 1260, durationMinutes: 75, cost: 250000, rating: 4.4, source: 'https://mia.vn/cam-nang-du-lich/top-quan-lau-da-lat-ngon-nuc-tieng-19708'),
  Place(id: 'dl-nem-ba-hung', name: 'Nem nướng Bà Hùng', city: 'Đà Lạt', category: 'food', address: '328 Phan Đình Phùng, Đà Lạt', lat: 11.9520, lng: 108.4370, openMinute: 660, closeMinute: 1260, durationMinutes: 45, cost: 50000, rating: 4.3, source: 'https://mytour.vn/en/blog/xep-hang/top-10-must-visit-long-established-restaurants-in-da-lat-mytour.html'),
  Place(id: 'dl-banh-trang-di-dinh', name: 'Bánh tráng nướng Dì Đinh', city: 'Đà Lạt', category: 'food', address: '26 Hoàng Diệu, Đà Lạt', lat: 11.9380, lng: 108.4300, openMinute: 810, closeMinute: 1200, durationMinutes: 40, cost: 30000, rating: 4.2, source: 'https://mia.vn/cam-nang-du-lich/bo-tui-ngay-dia-chi-10-quan-ban-banh-trang-nuong-ngon-xuat-sac-giua-long-da-lat-1283'),

  // ---------- Hội An: tham quan ----------
  Place(id: 'ha-pho-co', name: 'Phố cổ Hội An', city: 'Hội An', category: 'culture', lat: 15.8770, lng: 108.3280, openMinute: 420, closeMinute: 1320, durationMinutes: 120, cost: 120000, rating: 4.7, description: 'Vé tham quan gồm nhiều điểm trong phố cổ'),
  Place(id: 'ha-chua-cau', name: 'Chùa Cầu Hội An', city: 'Hội An', category: 'culture', lat: 15.8774, lng: 108.3262, openMinute: 420, closeMinute: 1260, durationMinutes: 30, cost: 0, rating: 4.5),
  Place(id: 'ha-phuc-kien', name: 'Hội quán Phúc Kiến', city: 'Hội An', category: 'culture', address: '46 Trần Phú, Hội An', lat: 15.8778, lng: 108.3297, openMinute: 450, closeMinute: 1050, durationMinutes: 30, cost: 0, rating: 4.5),
  Place(id: 'ha-cho', name: 'Chợ Hội An', city: 'Hội An', category: 'shopping', lat: 15.8768, lng: 108.3307, openMinute: 360, closeMinute: 1080, durationMinutes: 45, cost: 0, rating: 4.2),
  Place(id: 'ha-cho-dem', name: 'Chợ đêm Nguyễn Hoàng Hội An', city: 'Hội An', category: 'nightlife', lat: 15.8762, lng: 108.3268, openMinute: 1050, closeMinute: 1320, durationMinutes: 60, cost: 50000, rating: 4.3),
  Place(id: 'ha-hoa-dang', name: 'Thả đèn hoa đăng sông Hoài', city: 'Hội An', category: 'nightlife', lat: 15.8763, lng: 108.3275, openMinute: 1080, closeMinute: 1320, durationMinutes: 30, cost: 30000, rating: 4.5),
  Place(id: 'ha-an-bang', name: 'Biển An Bàng', city: 'Hội An', category: 'relax', lat: 15.9130, lng: 108.3440, openMinute: 360, closeMinute: 1080, durationMinutes: 150, cost: 0, rating: 4.6),
  Place(id: 'ha-bay-mau', name: 'Rừng dừa Bảy Mẫu', city: 'Hội An', category: 'adventure', lat: 15.8790, lng: 108.3640, openMinute: 420, closeMinute: 1020, durationMinutes: 90, cost: 150000, rating: 4.4, description: 'Đi thuyền thúng'),
  Place(id: 'ha-thanh-ha', name: 'Làng gốm Thanh Hà', city: 'Hội An', category: 'culture', lat: 15.8770, lng: 108.3070, openMinute: 480, closeMinute: 1050, durationMinutes: 60, cost: 35000, rating: 4.2),
  Place(id: 'ha-tra-que', name: 'Làng rau Trà Quế', city: 'Hội An', category: 'nature', lat: 15.9010, lng: 108.3380, openMinute: 420, closeMinute: 1020, durationMinutes: 90, cost: 50000, rating: 4.3),

  // ---------- Hội An: ăn uống (quán cụ thể) ----------
  Place(id: 'ha-reaching-out', name: 'Reaching Out Tea House', city: 'Hội An', category: 'cafe', address: '131 Trần Phú, Hội An', lat: 15.8771, lng: 108.3283, openMinute: 510, closeMinute: 1140, durationMinutes: 60, cost: 80000, rating: 4.6, description: 'Nhà trà do người khiếm thính phục vụ', source: 'https://travel.sygic.com/es/poi/reaching-out-tea-house-poi:64497'),
  Place(id: 'ha-banh-mi-phuong', name: 'Bánh mì Phượng', city: 'Hội An', category: 'food', address: '2B Phan Châu Trinh, Hội An', lat: 15.8796, lng: 108.3318, openMinute: 420, closeMinute: 1200, durationMinutes: 30, cost: 35000, rating: 4.5, source: 'https://mia.vn/cam-nang-du-lich/xep-hang-mua-banh-mi-phuong-noi-tieng-o-pho-co-hoi-an-329'),
  Place(id: 'ha-com-ga-ba-buoi', name: 'Cơm gà Bà Buội', city: 'Hội An', category: 'food', address: '22 Phan Châu Trinh, Hội An', lat: 15.8789, lng: 108.3300, openMinute: 630, closeMinute: 1200, durationMinutes: 45, cost: 60000, rating: 4.2, source: 'https://vnexpress.net/nuc-long-com-ga-ba-buoi-o-hoi-an-3124427.html'),
  Place(id: 'ha-cao-lau-thanh', name: 'Cao lầu Thanh', city: 'Hội An', category: 'food', address: '26 Thái Phiên, Hội An', lat: 15.8805, lng: 108.3290, openMinute: 420, closeMinute: 810, durationMinutes: 40, cost: 35000, rating: 4.3, description: 'Một số nguồn ghi chỉ bán đến 13h30', source: 'https://vinwonders.com/vi/wonderpedia/news/cao-lau-hoi-an-list-10-quan-ngon-pho-hoi/'),
  Place(id: 'ha-mi-quang-ong-hai', name: 'Mì Quảng Ông Hai', city: 'Hội An', category: 'food', address: '6A Trương Minh Lượng, Hội An', lat: 15.8800, lng: 108.3350, openMinute: 450, closeMinute: 1260, durationMinutes: 40, cost: 40000, rating: 4.5, source: 'https://vinwonders.com/vi/wonderpedia/news/top-12-quan-mi-quang-hoi-an/'),
  Place(id: 'ha-white-rose', name: 'White Rose - Bánh bao bánh vạc', city: 'Hội An', category: 'food', address: '533 Hai Bà Trưng, Hội An', lat: 15.8850, lng: 108.3270, openMinute: 480, closeMinute: 1200, durationMinutes: 45, cost: 90000, rating: 4.4, source: 'https://vinpearl.com/vi/review-banh-vac-hoi-an'),
];
