import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_planner/app_state.dart';
import 'package:travel_planner/main.dart';
import 'package:travel_planner/screens/auth/auth_common.dart';
import 'package:travel_planner/screens/root_gate.dart';
import 'package:travel_planner/services/auth_events.dart';
import 'package:travel_planner/services/local_repository.dart';
import 'package:travel_planner/settings.dart';
import 'package:travel_planner/ui/place_photo.dart';

/// Giả lập máy chủ: gửi link, nhận mã 123456, đặt mật khẩu mới.
class _FakeRepo extends LocalRepository {
  final _events = StreamController<void>.broadcast();
  bool signedIn = false;
  bool recovering = false;
  bool failUpdate = false;
  String? linkError;
  String? resetTo;
  String? newPassword;

  void openRecovery() {
    signedIn = recovering = true;
    _events.add(null);
  }

  @override
  bool get needsSignIn => !signedIn;
  @override
  String? get accountEmail => 'an@example.com';
  @override
  Stream<void> get authChanges => _events.stream;
  @override
  bool get supportsPasswordReset => true;
  @override
  bool get inPasswordRecovery => recovering;
  @override
  String? takeLinkError() {
    final e = linkError;
    linkError = null;
    return e;
  }

  @override
  Future<void> resetPassword(String email) async => resetTo = email;
  @override
  Future<void> verifyResetCode(String email, String code) async {
    if (code != '123456') throw Exception('sai mã');
    openRecovery();
  }

  @override
  Future<void> updatePassword(String password) async {
    if (failUpdate) throw Exception('từ chối');
    newPassword = password;
  }

  @override
  Future<void> finishPasswordRecovery() => signOut();
  @override
  Future<void> signOut() async {
    signedIn = recovering = false;
    _events.add(null);
  }

  void failLink() {
    linkError = 'expired';
    _events.add(null);
  }
}

Future<_FakeRepo> _pump(WidgetTester tester) async {
  PlacePhoto.networkEnabled = false;
  authNotice.value = null;
  tester.view.physicalSize = const Size(360 * 3, 740 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'settings.intro_seen': true});
  final settings = AppSettings();
  await settings.load();
  final repo = _FakeRepo();
  await repo.init();
  await tester.pumpWidget(HabitPlannerApp(state: AppState(repo), settings: settings));
  await tester.pump(RootGate.splashDuration + const Duration(milliseconds: 100));
  await tester.pumpAndSettle();
  return repo;
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Future<void> _fill(WidgetTester tester, String a, String b) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Mật khẩu mới'), a);
  await tester.enterText(find.widgetWithText(TextFormField, 'Nhập lại mật khẩu'), b);
}

void main() {
  test('Phiên tự gia hạn không làm giao diện nạp lại; đổi người và khôi phục thì có', () {
    final f = AuthEventFilter('a');
    expect(f.accept(isRecovery: false, uid: 'a'), isFalse);
    expect(f.accept(isRecovery: false, uid: 'b'), isTrue);
    expect(f.accept(isRecovery: true, uid: 'b'), isTrue);
    expect(f.recovering, isTrue);
    expect(f.accept(isRecovery: false, uid: 'b'), isFalse);
    expect(f.recovering, isTrue);
    expect(f.accept(isRecovery: false, uid: null), isTrue);
    expect(f.recovering, isFalse);
    expect(f.accept(isRecovery: true, uid: null), isFalse);
  });

  testWidgets('Quên mật khẩu bằng mã: nhập mã, đặt mật khẩu, về màn đăng nhập', (tester) async {
    final repo = await _pump(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'an@example.com');
    await _tap(tester, 'Quên mật khẩu?');
    expect(repo.resetTo, 'an@example.com');
    await tester.enterText(find.byKey(const ValueKey('reset-code')), '123456');
    await _tap(tester, 'Xác nhận mã');
    expect(find.text('Đặt mật khẩu mới'), findsOneWidget);

    await _fill(tester, 'matkhaumoi', 'khac');
    await _tap(tester, 'Lưu mật khẩu mới');
    expect(find.text('Mật khẩu nhập lại không khớp'), findsOneWidget);
    expect(repo.newPassword, isNull);

    await _fill(tester, 'matkhaumoi', 'matkhaumoi');
    await _tap(tester, 'Lưu mật khẩu mới');
    expect(repo.newPassword, 'matkhaumoi');
    expect(find.text('Chào mừng trở lại'), findsOneWidget);
    expect(find.text('Đã đổi mật khẩu. Mời bạn đăng nhập lại.'), findsOneWidget);
  });

  testWidgets('Mã sai thì báo lỗi và ở lại màn đăng nhập', (tester) async {
    final repo = await _pump(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'an@example.com');
    await _tap(tester, 'Quên mật khẩu?');
    await tester.enterText(find.byKey(const ValueKey('reset-code')), '000000');
    await _tap(tester, 'Xác nhận mã');
    expect(repo.recovering, isFalse);
    expect(find.textContaining('sai mã'), findsOneWidget);
    expect(find.text('Chào mừng trở lại'), findsOneWidget);
  });

  testWidgets('Mở link khôi phục; máy chủ từ chối thì ở lại, bấm Huỷ thì không đổi gì', (tester) async {
    final repo = await _pump(tester);
    repo.failUpdate = true;
    repo.openRecovery();
    await tester.pumpAndSettle();
    await _fill(tester, 'matkhaumoi', 'matkhaumoi');
    await _tap(tester, 'Lưu mật khẩu mới');
    expect(find.text('Đặt mật khẩu mới'), findsOneWidget);
    expect(find.textContaining('từ chối'), findsOneWidget);
    await _tap(tester, 'Huỷ');
    expect(repo.newPassword, isNull);
    expect(find.text('Chào mừng trở lại'), findsOneWidget);
  });

  testWidgets('Link hết hạn thì màn đăng nhập báo rõ', (tester) async {
    final repo = await _pump(tester);
    repo.failLink();
    await tester.pumpAndSettle();
    expect(find.textContaining('Link không dùng được'), findsOneWidget);
  });
}
