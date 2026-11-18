import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:travel_planner/app_state.dart';
import 'package:travel_planner/main.dart';
import 'package:travel_planner/screens/root_gate.dart';
import 'package:travel_planner/services/local_repository.dart';
import 'package:travel_planner/settings.dart';
import 'package:travel_planner/ui/place_photo.dart';

void _phoneSize(WidgetTester tester) {
  PlacePhoto.networkEnabled = false; // môi trường test chặn mạng
  tester.view.physicalSize = const Size(360 * 3, 740 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Khách đã qua giới thiệu và đã khai báo nhịp sinh hoạt.
Map<String, Object> _guest([Map<String, Object> extra = const {}]) => {
      'settings.intro_seen': true,
      'auth.current': 'guest',
      'u.guest.routine': '{}',
      ...extra,
    };

Future<(AppState, AppSettings)> _pumpApp(WidgetTester tester, Map<String, Object> prefs) async {
  _phoneSize(tester);
  SharedPreferences.setMockInitialValues(prefs);
  final settings = AppSettings();
  await settings.load();
  final repo = LocalRepository();
  await repo.init();
  final state = AppState(repo);
  await tester.pumpWidget(HabitPlannerApp(state: state, settings: settings));
  await tester.pump(RootGate.splashDuration + const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
  return (state, settings);
}

Future<void> _signUp(WidgetTester tester, String email, String password) async {
  await tester.ensureVisible(find.text('Đăng ký'));
  await tester.tap(find.text('Đăng ký'));
  await tester.pumpAndSettle();
  await tester.enterText(find.widgetWithText(TextFormField, 'Email'), email);
  await tester.enterText(find.widgetWithText(TextFormField, 'Mật khẩu'), password);
  await tester.enterText(find.widgetWithText(TextFormField, 'Nhập lại mật khẩu'), password);
  await tester.ensureVisible(find.widgetWithText(FilledButton, 'Đăng ký'));
  await tester.tap(find.widgetWithText(FilledButton, 'Đăng ký'));
  await tester.pumpAndSettle();

  // Quay về màn Đăng nhập: báo thành công, email đã điền sẵn -> nhập mật khẩu và đăng nhập.
  expect(find.text('Chào mừng trở lại'), findsOneWidget);
  expect(find.text('Đăng ký thành công! Mời bạn đăng nhập.'), findsOneWidget);
  expect(find.widgetWithText(TextFormField, email), findsOneWidget);
  await tester.enterText(find.widgetWithText(TextFormField, 'Mật khẩu'), password);
  await tester.ensureVisible(find.widgetWithText(FilledButton, 'Đăng nhập'));
  await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Lần đầu: giới thiệu -> đăng ký bằng email (trên máy) -> nhịp sinh hoạt -> Dashboard',
      (tester) async {
    final (state, settings) = await _pumpApp(tester, {});

    // Giới thiệu: Tiếp -> trang 2, Bỏ qua -> xong
    expect(find.text('Thói quen mỗi ngày'), findsOneWidget);
    await tester.tap(find.text('Tiếp'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bỏ qua'));
    await tester.pumpAndSettle();
    expect(settings.introSeen, isTrue);

    // Màn đăng nhập: ô email/mật khẩu dùng được; Google/Facebook ghi rõ cần máy chủ.
    expect(find.text('Chào mừng trở lại'), findsOneWidget);
    expect(find.text('Cần kết nối máy chủ'), findsOneWidget);
    await _signUp(tester, 'an@example.com', 'matkhau123');
    expect(state.repo.accountEmail, 'an@example.com');

    // Nhịp sinh hoạt (chỉ còn giờ dậy / ăn / ngủ) -> Dashboard
    expect(find.text('Nhịp sinh hoạt của bạn'), findsOneWidget);
    expect(find.text('Thức dậy'), findsOneWidget);
    await tester.tap(find.text('Bắt đầu'));
    await tester.pumpAndSettle();
    // Trang chủ kiểu app du lịch, rồi sang tab Thói quen.
    expect(find.text('Lên lịch trình'), findsOneWidget);
    await tester.tap(find.text('Thói quen'));
    await tester.pumpAndSettle();
    expect(find.text('Thói quen hôm nay'), findsOneWidget);
    expect(find.text('Tạo thói quen mới'), findsOneWidget);
  });

  testWidgets('Đăng xuất rồi đăng nhập sai mật khẩu thì báo lỗi dễ hiểu', (tester) async {
    await _pumpApp(tester, {'settings.intro_seen': true});
    await _signUp(tester, 'an@example.com', 'matkhau123');
    await tester.tap(find.text('Bắt đầu'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.widgetWithText(OutlinedButton, 'Đăng xuất'), 200);
    await tester.ensureVisible(find.widgetWithText(OutlinedButton, 'Đăng xuất'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'Đăng xuất'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng xuất'));
    await tester.pumpAndSettle();
    expect(find.text('Chào mừng trở lại'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'an@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Mật khẩu'), 'sai-mat-khau');
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.pumpAndSettle();
    expect(find.text('Email hoặc mật khẩu không đúng'), findsOneWidget);
  });

  testWidgets('Tạo thói quen (gõ không dấu, tự chọn thời gian) rồi Check-in: +XP, chuỗi, lên cấp',
      (tester) async {
    final (state, _) = await _pumpApp(tester, _guest({'u.guest.stats': '{"xp": 95, "freezes": 1}'}));

    await tester.tap(find.text('Thói quen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thói quen mới'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'chay bo');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chạy bộ').last);
    await tester.pumpAndSettle();

    // Người dùng tự chọn: làm 45 phút, nghỉ 10 phút
    final page = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;
    await tester.scrollUntilVisible(find.text('45 phút'), 200, scrollable: page);
    await tester.ensureVisible(find.text('45 phút'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('45 phút'));
    await tester.scrollUntilVisible(find.text('10 phút').last, 200, scrollable: page);
    await tester.ensureVisible(find.text('10 phút').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('10 phút').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    final habit = state.habits.single;
    expect(habit.name, 'Chạy bộ');
    expect(habit.durationMinutes, 45);
    expect(habit.restMinutes, 10);
    expect(habit.reminderMinute, isNotNull, reason: 'thói quen mới được gợi ý giờ nhắc');
    expect(find.text('Chạy bộ'), findsOneWidget);

    await tester.tap(find.byTooltip('Check-in'));
    await tester.pumpAndSettle();
    expect(find.text('Lên cấp!'), findsOneWidget);
    await tester.tap(find.text('Tuyệt vời'));
    await tester.pumpAndSettle();
    expect(find.text('+10 XP'), findsOneWidget);
    expect(state.stats.level, 2);
    expect(state.habits.single.currentStreak, 1);
    expect(find.byTooltip('Đã check-in'), findsOneWidget);
  });

  testWidgets('Đến giờ: thanh nhắc hiện, bấm Check-in trên thanh nhắc', (tester) async {
    final now = DateTime.now();
    final start = (now.hour * 60 + now.minute - 1).clamp(0, 1380);
    final habit = {
      'id': 'run',
      'name': 'Chạy bộ',
      'category': 'exercise',
      'weekdays': [1, 2, 3, 4, 5, 6, 7],
      'reminder_minute': start,
      'duration_minutes': 30,
      'created_at': now.toIso8601String(),
    };
    final (state, _) = await _pumpApp(tester, _guest({'u.guest.habits': jsonEncode([habit])}));

    expect(find.text('Đến giờ rồi · 30 phút'), findsOneWidget);
    expect(find.text('Bỏ qua hôm nay'), findsOneWidget);
    await tester.tap(find.text('Check-in').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Đến giờ rồi'), findsNothing);
    expect(state.habits.single.checkedInOn(now), isTrue);
  });

  testWidgets('Cài đặt: đổi ngôn ngữ, giao diện; khách bấm tạo tài khoản thì về màn đăng nhập', (tester) async {
    final (_, settings) = await _pumpApp(tester, _guest());

    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('English'), 200);
    await tester.ensureVisible(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(settings.locale.languageCode, 'en');
    expect(find.text('Home'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Dark'), -200);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(settings.themeMode, ThemeMode.dark);

    await tester.scrollUntilVisible(find.text('Create account / sign in'), 200);
    await tester.ensureVisible(find.text('Create account / sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create account / sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Du lịch: chọn sở thích ngay trong chuyến đi, có chỉ đường Google Maps', (tester) async {
    await _pumpApp(tester, _guest());

    await tester.tap(find.text('Lên lịch trình'));
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(find.text('Bạn thích loại địa điểm nào?'), findsOneWidget);
    final page = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Nhịp đi chơi'), 200, scrollable: page);
    expect(find.text('Nhịp đi chơi'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Gợi ý lịch trình'), 200, scrollable: page);
    await tester.tap(find.text('Gợi ý lịch trình'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ngày 1'), findsOneWidget);
    expect(find.text('Chỉ đường'), findsWidgets);
    expect(find.text('Lộ trình cả ngày'), findsOneWidget);
  });

  testWidgets('Trang chủ: tìm "chua cau" không dấu -> mở địa điểm -> bấm ♥ -> có trong tab Đã lưu',
      (tester) async {
    final (state, _) = await _pumpApp(tester, _guest());

    expect(find.text('Điểm đến nổi bật'), findsOneWidget);
    await tester.tap(find.text('Tìm địa điểm, món ăn, quán cà phê…'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'chua cau');
    await tester.pumpAndSettle();
    expect(find.text('Chùa Cầu Hội An'), findsOneWidget);

    await tester.tap(find.text('Chùa Cầu Hội An'));
    await tester.pumpAndSettle();
    expect(find.text('Giới thiệu'), findsOneWidget);
    await tester.tap(find.byTooltip('Lưu').first);
    await tester.pumpAndSettle();
    expect(state.isFavorite('ha-chua-cau'), isTrue);

    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đã lưu').last);
    await tester.pumpAndSettle();
    expect(find.text('Địa điểm đã lưu'), findsOneWidget);
    expect(find.text('Chùa Cầu Hội An'), findsOneWidget);
  });
}
