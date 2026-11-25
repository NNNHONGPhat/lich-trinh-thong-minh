/// Ảnh địa điểm lấy từ Wikimedia Commons (giấy phép tự do, cần ghi nguồn).
/// File này được sinh tự động từ kết quả tra cứu; xem `placePhotoList`.
class PhotoCredit {
  const PhotoCredit({
    required this.id,
    required this.author,
    required this.license,
    required this.source,
    this.licenseUrl,
    this.illustrative = false,
    this.url,
    this.assetPath,
  });

  final String id;
  final String author;
  final String license;

  /// Trang mô tả ảnh trên Wikimedia Commons.
  final String source;
  final String? licenseUrl;

  /// Ảnh minh hoạ (món ăn / hoạt động), không chụp tại đúng địa điểm đó.
  final bool illustrative;

  /// Ảnh tải qua mạng (Wikimedia). Null = ảnh đóng gói sẵn trong app.
  final String? url;

  bool get isRemote => url != null;

  /// Dùng lại một ảnh có sẵn làm ảnh minh hoạ (vd. ảnh món ăn cho quán không có ảnh).
  final String? assetPath;

  String get asset => assetPath ?? 'assets/places/$id.jpg';
  String get credit => '$author · $license · Wikimedia Commons';
}

const placePhotoList = <PhotoCredit>[
  PhotoCredit(id: 'city-dalat', author: 'lionlyonne', license: 'CC BY-SA 2.0', licenseUrl: 'https://creativecommons.org/licenses/by-sa/2.0', source: 'https://commons.wikimedia.org/wiki/File:Da_Lat,_view_to_Xuan_Huong_lake.jpg', illustrative: false),
  PhotoCredit(id: 'city-hoian', author: 'Christophe95', license: 'CC BY-SA 4.0', licenseUrl: 'https://creativecommons.org/licenses/by-sa/4.0', source: 'https://commons.wikimedia.org/wiki/File:Lanterns_in_Hoi_An_3.jpg', illustrative: false),
  // Ảnh thành phố cho các điểm đến chưa có địa danh nào có ảnh (chọn tay trên Wikimedia Commons).
  PhotoCredit(id: 'city-vinh', author: 'Nhcuong81', license: 'CC BY-SA 3.0', licenseUrl: 'https://creativecommons.org/licenses/by-sa/3.0', source: 'https://commons.wikimedia.org/wiki/File:Thanh_vinh_nhin_tu_nui_quyet.jpg'),
  PhotoCredit(id: 'city-hatien', author: 'Anszu', license: 'CC BY-SA 3.0', licenseUrl: 'https://creativecommons.org/licenses/by-sa/3.0', source: 'https://commons.wikimedia.org/wiki/File:Ha_Tien_waterfrond.jpg'),
  PhotoCredit(id: 'city-pleiku', author: 'Pxchanh', license: 'CC0', licenseUrl: 'http://creativecommons.org/publicdomain/zero/1.0/deed.en', source: 'https://commons.wikimedia.org/wiki/File:Bi%E1%BB%83n_H%E1%BB%93_-_Pleiku,_Gia_Lai,_Vi%E1%BB%87t_Nam.jpg'),
  PhotoCredit(id: 'city-mocchau', author: 'Linh Pham linharex', license: 'CC0', licenseUrl: 'http://creativecommons.org/publicdomain/zero/1.0/deed.en', source: 'https://commons.wikimedia.org/wiki/File:M%E1%BB%99c_Ch%C3%A2u_District,_Vietnam_(Unsplash).jpg'),
  PhotoCredit(id: 'city-kontum', author: 'Rdavout', license: 'CC BY-SA 3.0', licenseUrl: 'https://creativecommons.org/licenses/by-sa/3.0', source: 'https://commons.wikimedia.org/wiki/File:Kontum_wooden_catholic_church.jpg'),
  PhotoCredit(id: 'dl-ho-xuan-huong', author: 'P. Hughes', license: 'CC BY 4.0', licenseUrl: 'https://creativecommons.org/licenses/by/4.0', source: 'https://commons.wikimedia.org/wiki/File:Da_Lat_-_Xuan_Huong_Lake.jpg', illustrative: false),
  PhotoCredit(id: 'dl-cho', author: 'DHN', license: 'CC BY-SA 3.0', licenseUrl: 'https://creativecommons.org/licenses/by-sa/3.0', source: 'https://commons.wikimedia.org/wiki/File:Ch%E1%BB%A3_%C4%90%C3%A0_L%E1%BA%A1t_to%C3%A0n_c%E1%BA%A3nh.jpg', illustrative: false),
  PhotoCredit(id: 'dl-cho-dem', author: 'The Erica Chang', license: 'CC BY 3.0', licenseUrl: 'https://creativecommons.org/licenses/by/3.0', source: 'https://commons.wikimedia.org/wiki/File:Dalat_night_market_-_panoramio.jpg', illustrative: false),
  PhotoCredit(id: 'dl-truc-lam', author: 'The original uploader was Liftold at Vietnamese Wikipedia.', license: 'CC BY-SA 3.0', licenseUrl: 'https://creativecommons.org/licenses/by-sa/3.0', source: 'https://commons.wikimedia.org/wiki/File:Zen_Monastery_Truc_Lam_Da_Lat.JPG', illustrative: false),
  PhotoCredit(id: 'dl-tuyen-lam', author: 'Diane Selwyn', license: 'Public domain', licenseUrl: null, source: 'https://commons.wikimedia.org/wiki/File:Tuyen_Lam_Lake_01.jpg', illustrative: false),
  PhotoCredit(id: 'dl-datanla', author: 'Du Tran', license: 'CC BY 2.0', licenseUrl: 'https://creativecommons.org/licenses/by/2.0', source: 'https://commons.wikimedia.org/wiki/File:Datanla_Waterfall_1.jpg', illustrative: false),
  PhotoCredit(id: 'dl-ga', author: 'Diane Selwyn (talk)', license: 'Public domain', licenseUrl: null, source: 'https://commons.wikimedia.org/wiki/File:Da_Lat_train_station_02.JPG', illustrative: false),
  PhotoCredit(id: 'dl-cau-dat', author: 'ℍmoong', license: 'CC BY 2.0', licenseUrl: 'https://creativecommons.org/licenses/by/2.0', source: 'https://commons.wikimedia.org/wiki/File:%C4%90%E1%BB%93i_ch%C3%A8_C%E1%BA%A7u_%C4%90%E1%BA%A5t,_th%C3%A1ng_11_n%C4%83m_2011_-_2.jpg', illustrative: false),
  PhotoCredit(id: 'dl-dinh-3', author: 'Diane Selwyn (talk)', license: 'Public domain', licenseUrl: null, source: 'https://commons.wikimedia.org/wiki/File:Bao_Dai%27s_Summer_Palace_08.jpg', illustrative: false),
  PhotoCredit(id: 'dl-vuon-hoa', author: 'Diane Selwyn', license: 'CC BY-SA 3.0', licenseUrl: 'https://creativecommons.org/licenses/by-sa/3.0', source: 'https://commons.wikimedia.org/wiki/File:Da_Lat_Flower_Park_01.jpg', illustrative: false),
  PhotoCredit(id: 'dl-nha-tho', author: 'calflier001', license: 'CC BY-SA 2.0', licenseUrl: 'https://creativecommons.org/licenses/by-sa/2.0', source: 'https://commons.wikimedia.org/wiki/File:DA_LAT_CATHEDERAL_VIETNAM_JAN_2012_(6821878370).jpg', illustrative: false),
  PhotoCredit(id: 'dl-cafe-tung', author: 'HungryHuy', license: 'CC BY 2.0', licenseUrl: 'https://creativecommons.org/licenses/by/2.0', source: 'https://commons.wikimedia.org/wiki/File:Vietnamese_coffee_brewing_with_metal_filter.jpg', illustrative: true),
  PhotoCredit(id: 'dl-banh-can-nha-chung', author: 'Saigon Time', license: 'CC0', licenseUrl: 'http://creativecommons.org/publicdomain/zero/1.0/deed.en', source: 'https://commons.wikimedia.org/wiki/File:B%C3%A1nh_c%C4%83n_in_phan_rang,_vietnam.jpg', illustrative: true),
  PhotoCredit(id: 'dl-nem-ba-hung', author: 'Index Librorum Permissorum', license: 'CC0', licenseUrl: 'http://creativecommons.org/publicdomain/zero/1.0/deed.en', source: 'https://commons.wikimedia.org/wiki/File:Nem_Nuong_2018-07-29.jpg', illustrative: true),
  PhotoCredit(id: 'dl-banh-trang-di-dinh', author: 'Blueconcorde', license: 'CC0', licenseUrl: 'http://creativecommons.org/publicdomain/zero/1.0/deed.en', source: 'https://commons.wikimedia.org/wiki/File:Banh_trang_nuong_dalat.jpg', illustrative: true),
  PhotoCredit(id: 'ha-pho-co', author: 'Steffen Schmitz (more photos)', license: 'CC BY-SA 4.0', licenseUrl: 'https://creativecommons.org/licenses/by-sa/4.0', source: 'https://commons.wikimedia.org/wiki/File:H%E1%BB%99i_An,_Ancient_Town,_2020-01_CN-11.jpg', illustrative: false),
  PhotoCredit(id: 'ha-chua-cau', author: 'Steffen Schmitz (more photos)', license: 'CC BY-SA 4.0', licenseUrl: 'https://creativecommons.org/licenses/by-sa/4.0', source: 'https://commons.wikimedia.org/wiki/File:H%E1%BB%99i_An,_Ch%C3%B9a_C%E1%BA%A7u,_2020-01_CN-02.jpg', illustrative: false),
  PhotoCredit(id: 'ha-phuc-kien', author: 'Chainwit.', license: 'CC BY 4.0', licenseUrl: 'https://creativecommons.org/licenses/by/4.0', source: 'https://commons.wikimedia.org/wiki/File:H%E1%BB%99i_An_2024_-_Fujian_Assembly_Hall_(H%E1%BB%99i_qu%C3%A1n_Ph%C3%BAc_Ki%E1%BA%BFn_,_%E6%9C%83%E5%AE%89%E7%A6%8F%E5%BB%BA%E6%9C%83%E9%A4%A8)_-_img_01.jpg', illustrative: false),
  PhotoCredit(id: 'ha-cho', author: 'Gary Todd from Xinzheng, China', license: 'CC0', licenseUrl: 'http://creativecommons.org/publicdomain/zero/1.0/deed.en', source: 'https://commons.wikimedia.org/wiki/File:Hoi_An_Central_Market_(15242392187).jpg', illustrative: false),
  PhotoCredit(id: 'ha-hoa-dang', author: 'lumoplank', license: 'CC0', licenseUrl: 'http://creativecommons.org/publicdomain/zero/1.0/deed.en', source: 'https://commons.wikimedia.org/wiki/File:Hoi_An_-_HoiAn1441.jpg', illustrative: false),
  PhotoCredit(id: 'ha-reaching-out', author: 'Tonbi ko', license: 'CC BY-SA 4.0', licenseUrl: 'https://creativecommons.org/licenses/by-sa/4.0', source: 'https://commons.wikimedia.org/wiki/File:Vietnamese_tea_set.JPG', illustrative: true),
  PhotoCredit(id: 'ha-banh-mi-phuong', author: 'Chainwit.', license: 'CC BY 4.0', licenseUrl: 'https://creativecommons.org/licenses/by/4.0', source: 'https://commons.wikimedia.org/wiki/File:B%C3%A1nh_M%C3%AC_Ph%C6%B0%E1%BB%A3ng_(2024)_-_img_04.jpg', illustrative: false),
  PhotoCredit(id: 'ha-cao-lau-thanh', author: 'Chainwit.', license: 'CC BY 4.0', licenseUrl: 'https://creativecommons.org/licenses/by/4.0', source: 'https://commons.wikimedia.org/wiki/File:Cao_l%E1%BA%A7u_H%E1%BB%99i_An_(2024).jpg', illustrative: true),
  PhotoCredit(id: 'ha-mi-quang-ong-hai', author: 'Jpatokal', license: 'CC BY-SA 4.0', licenseUrl: 'https://creativecommons.org/licenses/by-sa/4.0', source: 'https://commons.wikimedia.org/wiki/File:Mi_Quang_1A_Danang.jpg', illustrative: true),
  PhotoCredit(id: 'ha-white-rose', author: 'Chainwit.', license: 'CC BY 4.0', licenseUrl: 'https://creativecommons.org/licenses/by/4.0', source: 'https://commons.wikimedia.org/wiki/File:B%C3%A1nh_bao_b%C3%A1nh_v%E1%BA%A1c_-_hoi_an_(2024).jpg', illustrative: true),
  PhotoCredit(id: 'ha-bay-mau', author: 'Chester Ho chesterho', license: 'CC0', licenseUrl: 'http://creativecommons.org/publicdomain/zero/1.0/deed.en', source: 'https://commons.wikimedia.org/wiki/File:Basket_Boat_and_the_Bamboo_forest_(Unsplash).jpg', illustrative: true),
  PhotoCredit(id: 'ha-tra-que', author: 'Andre Hospers', license: 'CC BY 4.0', licenseUrl: 'https://creativecommons.org/licenses/by/4.0', source: 'https://commons.wikimedia.org/wiki/File:Hoi_An,_Cam_Ha,_Tra_Que_(84988).jpg', illustrative: false),
];

final Map<String, PhotoCredit> _byId = {for (final p in placePhotoList) p.id: p};

/// Ảnh từ dữ liệu cả nước (tải qua mạng), đăng ký khi nạp dữ liệu.
final Map<String, PhotoCredit> _remote = {};

void registerRemotePhotos(Iterable<PhotoCredit> photos) {
  for (final p in photos) {
    _remote[p.id] = p;
  }
}

/// Tất cả ảnh đang dùng (để ghi nguồn).
List<PhotoCredit> get allPhotos => [
      ...placePhotoList,
      for (final p in _remote.values)
        if (p.assetPath == null) p, // bỏ ảnh minh hoạ dùng lại (đã ghi nguồn ở ảnh gốc)
    ];

PhotoCredit? photoFor(String id) => _byId[id] ?? _remote[id];


/// Số ảnh thật đang dùng (hiển thị ở trang chủ).
int get placePhotoCount => allPhotos.length;
