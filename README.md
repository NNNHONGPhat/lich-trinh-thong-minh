# Lịch trình thông minh

Ứng dụng gợi ý lịch trình theo thói quen: xây dựng thói quen hằng ngày và lên kế hoạch du lịch Việt Nam.

- **Tải và dùng thử:** https://lichtrinhthongminh.github.io
- **Nền tảng:** Android (APK), web (iPhone, iPad, máy tính)
- **Phiên bản:** 1.11.0

## Thông tin đồ án

| | |
|---|---|
| **Trường** | Trường Đại học Giao thông Vận tải TP. Hồ Chí Minh (UTH) |
| **Viện** | Viện Công nghệ thông tin và Điện, điện tử |
| **Môn học** | Đồ án thực tế công nghệ phần mềm |
| **Mã lớp HP** | 012012213903 |
| **Giảng viên hướng dẫn** | Lê Quốc Anh |
| **Nhóm thực hiện** | Nhóm 11 |

Thành viên nhóm:

1. Nguyễn Ngọc Hồng Phát
2. Trần Lương Minh Nghĩa
3. Trần Thị Ánh Nguyệt 
4. Huỳnh Thanh Nhân    
5. Nguyễn Thanh Hùng

## Bài toán

Người dùng thường phải dùng một app cho thói quen và một app khác cho du lịch, dù cả hai cùng phụ thuộc vào nhịp sinh hoạt: giờ dậy, giờ ăn, giờ ngủ. Ứng dụng dùng chung nhịp sinh hoạt đó để nhắc thói quen và xếp lịch tham quan, rồi điều chỉnh gợi ý theo phản hồi của người dùng.

## Chức năng

| Nhóm | Nội dung |
|---|---|
| Thói quen | Tạo, sửa, xoá; chọn ngày, giờ nhắc, thời lượng; check-in; chuỗi ngày, XP, cấp độ, đóng băng chuỗi |
| Nhắc nhở | Thông báo đúng giờ trên Android, tuỳ chọn nhắc trước hoặc kiểu báo thức |
| Khám phá | 39 điểm đến; tìm kiếm không dấu; địa điểm gần vị trí hiện tại; lưu yêu thích |
| Chuyến đi | Gợi ý lịch theo điểm đến, số ngày, sở thích, nhịp đi và ngân sách; chỉ đường bằng Google Maps |
| Điều chỉnh | Dời lịch khi trễ, đổi sang nơi trong nhà khi mưa, đổi giờ, đổi hoặc thêm điểm, sửa cả chuyến |
| Giá | Giá ước tính và giá do người dùng báo |
| Tài khoản | Email hoặc Google; quên mật khẩu bằng link hoặc mã; đồng bộ nhiều thiết bị |
| Giao diện | Tiếng Việt và tiếng Anh; sáng và tối |

## Công nghệ

| Thành phần | Lựa chọn |
|---|---|
| Ứng dụng | Flutter 3.50, Dart 3.14 |
| Quản lý trạng thái | `ChangeNotifier` và `InheritedNotifier` |
| Máy chủ | Supabase: PostgreSQL, Auth, Row Level Security |
| Thông báo, vị trí | `flutter_local_notifications`, `geolocator` |
| Dữ liệu | Wikidata, OpenStreetMap, Wikimedia Commons |
| Build và phát hành | GitHub Actions, GitHub Releases, GitHub Pages |

## Kiến trúc

```
Màn hình (lib/screens, lib/ui)
        │
AppState (lib/app_state.dart)
        ├── HabitEngine          luật check-in, chuỗi, XP
        ├── TravelRecommender    xếp lịch chuyến đi
        ├── HabitLearner         học từ phản hồi
        └── Repository           giao diện truy cập dữ liệu
              ├── SupabaseRepository   máy chủ, đồng bộ
              └── LocalRepository      lưu trên máy, dùng khi chưa cấu hình máy chủ
```

`RootGate` quyết định màn hiển thị: giới thiệu, đăng nhập, đặt mật khẩu mới, khai báo nhịp sinh hoạt hoặc màn chính.

## Sơ đồ thiết kế

File gốc mở bằng draw.io: [docs/uml/so-do-uml.drawio](docs/uml/so-do-uml.drawio)

| Loại | Sơ đồ |
|---|---|
| Use case | [Use case](docs/uml/use-case.png) |
| Kiến trúc | [Kiến trúc hệ thống](docs/uml/kien-truc.png), [Luồng màn hình](docs/uml/luong-man-hinh.png) |
| Lớp | [Tài khoản](docs/uml/lop-tai-khoan.png), [Thói quen](docs/uml/lop-thoi-quen.png), [Chuyến đi](docs/uml/lop-chuyen-di.png) |
| Tuần tự | [Đăng nhập](docs/uml/tuan-tu-dang-nhap.png), [Khôi phục mật khẩu](docs/uml/tuan-tu-khoi-phuc-mat-khau.png), [Check-in](docs/uml/tuan-tu-check-in.png), [Tạo chuyến đi](docs/uml/tuan-tu-tao-chuyen.png) |
| Hoạt động | [Xếp lịch một ngày](docs/uml/hoat-dong-xep-lich.png) |
| Cơ sở dữ liệu | [Lược đồ quan hệ](docs/uml/co-so-du-lieu.png) |

![Kiến trúc hệ thống](docs/uml/kien-truc.png)

## Thuật toán

### Xếp lịch du lịch

Thuật toán tham lam. Với mỗi ngày, app đặt bữa ăn quanh giờ ăn quen thuộc, rồi lần lượt chọn địa điểm còn mở cửa, kịp di chuyển và không vượt ngân sách. Điểm cơ bản của một địa điểm nằm trong khoảng 0 đến 1:

```
điểm = 0,40 × sở thích + 0,25 × độ nổi bật + 0,20 × mức yêu thích đã học + 0,15 × phù hợp ngân sách
```

- **Sở thích:** 1 nếu thuộc loại người dùng chọn, 0,25 nếu không.
- **Độ nổi bật:** suy từ điểm tham khảo, hoặc số bài Wikipedia về địa danh.
- **Phù hợp ngân sách:** giảm dần khi giá vượt 25% ngân sách ngày.
- **Di chuyển:** ước lượng từ khoảng cách đường chim bay, chưa dùng dữ liệu giao thông.

### Học từ phản hồi

Từ các lần hoàn thành, bỏ qua và chấm sao, app tính mức yêu thích từng loại trong khoảng -1 đến 1. Tỉ lệ hoàn thành được làm trơn Laplace, và kết quả nhân với độ tin cậy `min(1, số mẫu / 5)`. Đây là thống kê trên máy, không phải mô hình học sâu.

### Chuỗi và XP

- Chỉ tính những ngày phải làm theo lịch của thói quen.
- Duy trì chuỗi: `10 + min(2 × (chuỗi − 1), 20)` XP. Lần đầu, dùng đóng băng hoặc bắt đầu lại: 10 XP.
- Đứt chuỗi: dùng một lượt đóng băng nếu còn, nếu hết thì về 1.
- Tổng XP cần để đạt cấp L: `50 × (L − 1) × L`.

## Dữ liệu

| Nguồn | Nội dung | Giấy phép |
|---|---|---|
| Wikidata | 173 địa danh: tên, toạ độ, mô tả | CC0 |
| OpenStreetMap | 964 quán ăn, cà phê, chợ, công viên (trước khi lọc khi nạp) | ODbL, © OpenStreetMap contributors |
| Wikimedia Commons | Ảnh | Theo từng ảnh, ghi trong app ở mục Nguồn ảnh |
| Nhập tay | 33 địa điểm ở Đà Lạt và Hội An | Nguồn ghi trong dữ liệu khi có |

**Về giá:** khoảng giá của quán là mức do nhóm phát triển tự đặt theo loại quán, món và thành phố. Đây không phải số liệu khảo sát và chưa được đối chiếu với giá thật. App ghi rõ "ước tính". Giá người dùng báo được hiển thị bằng trung vị.

## Cơ sở dữ liệu và bảo mật

Lược đồ nằm ở [supabase/schema.sql](supabase/schema.sql): `profiles`, `habits`, `habit_checkins`, `plans`, `feedback_events`, `price_reports`, `places`. Bảng `tasks` thuộc phiên bản đầu.

- Row Level Security: mỗi người chỉ đọc và ghi dữ liệu của mình. Riêng `price_reports` cho người đã đăng nhập đọc chung, gồm cả mã tài khoản ngẫu nhiên.
- Khoá ký APK và cấu hình máy chủ nằm trong GitHub Secrets. Khoá publishable có trong app theo thiết kế của Supabase, quyền truy cập do RLS quyết định.
- Tài khoản lưu trên máy băm mật khẩu bằng PBKDF2-HMAC-SHA256.

## Chạy dự án

Không cần cài gì: mở [bản web](https://lichtrinhthongminh.github.io/app/) hoặc tải APK ở [trang tải](https://lichtrinhthongminh.github.io).

Chạy từ mã nguồn:

1. Cài [Git](https://git-scm.com/downloads) và [Flutter 3.50](https://docs.flutter.dev/install). Muốn chạy trên Android thì cài thêm Android Studio và JDK 17.
2. Tải mã nguồn và chạy bản web:

```bash
git clone https://github.com/NNNHONGPhat/lich-trinh-thong-minh.git
cd lich-trinh-thong-minh
flutter pub get
flutter run -d chrome
```

Không có cấu hình máy chủ thì app chạy ở chế độ lưu trên máy: vẫn đăng ký, tạo thói quen và chuyến đi được, nhưng không có đăng nhập Google, khôi phục mật khẩu và đồng bộ. Để dùng Supabase:

1. Tạo dự án Supabase và chạy `supabase/schema.sql` trong SQL Editor.
2. Authentication → URL Configuration → Redirect URLs: thêm `io.lichtrinh.app://login-callback` và địa chỉ bản web.
3. Đăng nhập Google: tạo OAuth client loại Web, redirect URI là `https://<dự án>.supabase.co/auth/v1/callback`, rồi khai báo ở Providers → Google.
4. Email khôi phục: cấu hình SMTP riêng, và thêm `{{ .Token }}` vào mẫu email Reset Password để gửi mã.
5. Chạy:

```bash
flutter run --dart-define=SUPABASE_URL=https://<dự án>.supabase.co --dart-define=SUPABASE_ANON_KEY=<publishable key>
```

## Kiểm thử và phát hành

```bash
flutter analyze
flutter test
```

Test tự động bao phủ luật thói quen, gợi ý và điều chỉnh lịch, tìm kiếm, ước tính giá, dữ liệu, khôi phục mật khẩu và một số luồng giao diện. Test dùng kho dữ liệu trên máy hoặc giả lập, chưa có test tích hợp với Supabase thật.

Mỗi lần đẩy lên `main`, GitHub Actions phân tích code, chạy test, rồi build APK đã ký và bản web. Việc đăng lên trang tải được làm riêng sau khi kiểm tra.

## Cấu trúc thư mục

```
lib/
  data/       nạp dữ liệu, ảnh, ước tính giá
  l10n/       chuỗi tiếng Việt và tiếng Anh
  models/     thói quen, chuyến đi, địa điểm
  screens/    các màn hình
  services/   nghiệp vụ, lưu trữ, nhắc nhở, vị trí
  ui/         thành phần giao diện dùng chung
docs/uml/     sơ đồ thiết kế
assets/       dữ liệu, ảnh, font, logo
supabase/     lược đồ cơ sở dữ liệu
test/         kiểm thử tự động
tool/         script thu thập dữ liệu
```

## Hạn chế

- Giá là ước tính, nhiều địa điểm chưa có ảnh riêng hoặc giờ mở cửa xác thực.
- Bản web không nhắc khi đã đóng, và chưa có app iOS trên App Store.
- "Trời mưa" và "Trễ giờ" do người dùng bấm, chưa nối dữ liệu thời tiết và giao thông. Dời giờ chưa kiểm tra lại giờ đóng cửa.
- Hoàn tác xoá thói quen không khôi phục lịch sử check-in trên máy chủ.
- Chất lượng gợi ý chưa được đánh giá bằng khảo sát người dùng.

## Hướng phát triển

- Nối API thời tiết và giao thông để tự đề xuất điều chỉnh.
- Bổ sung ảnh, giờ mở cửa và giá từ nguồn chính thức.
- Khảo sát người dùng để đánh giá gợi ý.
- Phát hành trên Google Play và App Store.

## Công cụ hỗ trợ

Dự án có sử dụng Claude (Anthropic) để hỗ trợ viết code, kiểm thử và tài liệu. Các commit liên quan được ghi đồng tác giả.
