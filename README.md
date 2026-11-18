# Gợi ý lịch trình thông minh theo thói quen

App Flutter gồm hai phần:

- **Hằng ngày – thói quen**: tạo thói quen (tên, tần suất theo thứ trong tuần, giờ nhắc,
  thời gian làm và thời gian nghỉ do người dùng tự chọn), check-in mỗi ngày để giữ
  **chuỗi (streak)**, nhận **XP**, **lên cấp**; lỡ một ngày thì dùng **Đóng băng chuỗi**.
  Luật check-in nằm ở `lib/services/habit_engine.dart`, theo đúng sơ đồ hoạt động
  "Check-in Thói quen Hằng ngày". App gợi ý giờ cho thói quen mới dựa trên giờ
  người dùng hay check-in, loại thói quen và nhịp sinh hoạt (tránh giờ ăn, giờ ngủ,
  thói quen khác).
- **Du lịch**: chọn điểm đến, số ngày, sở thích, nhịp đi chơi và (tuỳ chọn) ngân sách;
  app xếp lịch tham quan theo giờ mở cửa và giờ ăn quen thuộc, gom các điểm gần nhau,
  có nút chỉ đường Google Maps.

**Nhịp sinh hoạt** (giờ dậy, giờ ăn, giờ ngủ) dùng chung cho cả hai phần.

**Đăng nhập**: khi chưa cấu hình Supabase, đăng ký / đăng nhập bằng email vẫn dùng được
với tài khoản lưu trên máy (mật khẩu băm PBKDF2-SHA256, dữ liệu tách theo tài khoản),
hoặc "Dùng thử không cần tài khoản". Google / Facebook cần Supabase.

## Chạy app

```bash
flutter pub get
flutter run -d chrome            # chưa có Supabase: chọn "Dùng offline" ở màn đăng nhập
```

Dùng Supabase (đăng nhập và đồng bộ cloud):

1. Tạo project trên Supabase, mở SQL Editor và chạy `supabase/schema.sql`.
2. Chạy app với key của project (không commit key vào code):

```bash
flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co --dart-define=SUPABASE_ANON_KEY=<publishable key>
```

Nếu bảng `places` còn trống, app dùng dữ liệu mẫu (Đà Lạt, Hội An) trong `lib/data/sample_places.dart`. Giờ mở cửa và giá vé trong dữ liệu mẫu chỉ là ước lượng.

## Mở trên điện thoại

**Cách nhanh (cùng Wi-Fi, không cần cài gì):**

```bash
flutter build web --no-tree-shake-icons
dart path/to/serve.dart build/web 8080      # hoặc bất kỳ server tĩnh nào
```

Mở `http://<IP máy tính>:8080` trên trình duyệt điện thoại. Nếu Windows hỏi
quyền tường lửa cho `dart.exe`, chọn **Allow** (mạng Private).

**Cài APK lên Android:** cài Android Studio (kèm Android SDK), bật *USB debugging*
trên điện thoại, cắm cáp rồi chạy `flutter run`; hoặc `flutter build apk --release`
và chép file `build/app/outputs/flutter-apk/app-release.apk` sang điện thoại.

## Đăng nhập Google / Facebook

Nút "Tiếp tục với Google / Facebook" dùng Supabase Auth. Cần làm một lần:

1. **Supabase** → Authentication → URL Configuration → *Redirect URLs*, thêm:
   - `io.lichtrinh.app://login-callback` (app Android/iOS)
   - địa chỉ web của app, vd. `http://localhost:8080` (bản web)
2. **Google**: tạo OAuth Client ID (loại *Web application*) trong Google Cloud Console,
   thêm *Authorized redirect URI* là `https://<project>.supabase.co/auth/v1/callback`,
   rồi dán Client ID + Secret vào Supabase → Authentication → Providers → Google.
3. **Facebook**: tạo app tại developers.facebook.com, bật *Facebook Login*, thêm
   *Valid OAuth Redirect URI* là `https://<project>.supabase.co/auth/v1/callback`,
   rồi dán App ID + App Secret vào Supabase → Providers → Facebook.

Deep link `io.lichtrinh.app://login-callback` đã được khai báo trong
`android/app/src/main/AndroidManifest.xml` và `ios/Runner/Info.plist`.

## Nhắc lịch

- **Android / iOS**: thông báo hệ thống trước mỗi việc (mặc định 10 phút), kể cả
  khi đã tắt app, có nút *Đã làm*, *Bỏ qua*, *Nhắc lại ngày mai*.
- **Web**: trình duyệt không hỗ trợ đặt lịch thông báo, nên nhắc nhở hiện thành
  thanh nổi trong app khi app đang mở.
- Bật/tắt và chọn thời gian nhắc trước trong **Cài đặt → Nhắc nhở**.

## Dữ liệu du lịch cả nước

- `assets/data/places_vn.json`: khoảng 170 địa danh trên 34 điểm đến (Bắc, Trung, Nam),
  lấy từ **Wikidata** (tên, toạ độ, mô tả, độ nổi tiếng) và ảnh từ **Wikimedia Commons**
  (kèm tác giả và giấy phép). Ảnh được tải qua mạng khi xem.
- `lib/data/sample_places.dart`: 33 địa điểm nhập tay ở Đà Lạt và Hội An, gồm quán ăn
  và quán cà phê có địa chỉ cụ thể.
- Địa danh từ Wikidata **không có giá, giờ mở cửa và điểm đánh giá**; app ghi rõ
  "Chưa có thông tin · xem trên Google Maps" thay vì tự đặt số liệu.
- Sinh lại dữ liệu: chạy truy vấn `tool/wikidata_places.sparql` tại
  https://query.wikidata.org (tải kết quả dạng JSON), rồi:

```powershell
powershell -ExecutionPolicy Bypass -File tool/build_places.ps1 -WikidataJson <file.json>
```

## Độ chính xác dữ liệu

Quán ăn / cà phê trong dữ liệu mẫu là quán cụ thể có địa chỉ đường phố (kèm link
nguồn trong `source`). Giá và giờ mở cửa vẫn là **ước tính**, app hiển thị nhãn
"ước tính". Nút **Chỉ đường / Xem trên Maps** tìm địa điểm theo tên trên Google
Maps nên địa chỉ, giờ mở cửa và đánh giá lấy từ Google. Một địa điểm chỉ được
hiển thị giá như giá chính xác khi bảng `places` có `verified_at` (và nên có
`source` là link nguồn chính thức).

## Luồng màn hình

```
Splash ─► Giới thiệu (chỉ lần đầu, có Bỏ qua / Tiếp)
       ─► Đăng nhập / Đăng ký (Supabase Auth, email + mật khẩu)
          · chưa cấu hình Supabase -> nút "Dùng offline"
       ─► Khai báo thói quen (nếu chưa có)
       ─► Màn chính: Hằng ngày · Du lịch · Thói quen · Cài đặt
```

`lib/screens/root_gate.dart` quyết định hiển thị màn nào và tự chuyển màn khi
đăng nhập / đăng xuất. Cài đặt (ngôn ngữ Việt/Anh, giao diện Sáng/Tối/Hệ thống)
lưu trên máy trong `lib/settings.dart`; toàn bộ chuỗi hiển thị nằm trong
`lib/l10n/strings.dart`.

## Cấu trúc

```
lib/
  models/      HabitProfile, Place, DailyTask, Plan/PlanItem, FeedbackEvent
  services/    habit_learner, travel_recommender, daily_recommender,
               repository (Local | Supabase)
  screens/     splash, giới thiệu, auth/ (đăng nhập, đăng ký), cài đặt,
               Hằng ngày, Du lịch, Thói quen, chi tiết lịch
  l10n/        chuỗi tiếng Việt / tiếng Anh
  app_state.dart  state chung (ChangeNotifier + InheritedNotifier)
supabase/schema.sql  bảng + Row Level Security
test/                test cho thuật toán gợi ý và luồng onboarding
```

## Test

```bash
flutter test
```
