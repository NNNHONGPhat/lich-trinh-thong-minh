import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_planner/app_state.dart';
import 'package:travel_planner/data/task_templates.dart';
import 'package:travel_planner/models/habit.dart';
import 'package:travel_planner/models/routine.dart';
import 'package:travel_planner/services/habit_engine.dart';
import 'package:travel_planner/services/local_auth.dart';
import 'package:travel_planner/services/local_repository.dart';
import 'package:travel_planner/services/reminders.dart';
import 'package:travel_planner/settings.dart';
import 'package:travel_planner/utils/text.dart';

// Thứ Hai 1/12/2025 … để dễ tính thứ trong tuần.
final mon = DateTime(2025, 12, 1, 7, 0);
DateTime day(int offset, [int hour = 7]) => DateTime(2025, 12, 1 + offset, hour);

Habit _habit({Set<int> weekdays = Habit.allWeekdays}) =>
    Habit(id: 'h', name: 'Chạy bộ', createdAt: DateTime(2025, 11, 1), weekdays: weekdays);

CheckInResult _do(Habit h, PlayerStats st, DateTime at) => HabitEngine.checkIn(h, st, at, checkInId: 'c');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Check-in theo sơ đồ', () {
    test('Lần đầu: chuỗi = 1, +XP cơ bản', () {
      final r = _do(_habit(), const PlayerStats(), mon);
      expect(r.habit.currentStreak, 1);
      expect(r.xpGained, HabitEngine.baseXp);
      expect(r.habit.lastCheckIn, DateTime(2025, 12, 1));
    });

    test('Không check-in 2 lần một ngày, không check-in ngày không có lịch', () {
      final r = _do(_habit(), const PlayerStats(), mon);
      expect(HabitEngine.validate(r.habit, mon.add(const Duration(hours: 5))), CheckInError.alreadyCheckedIn);
      final weekdaysOnly = _habit(weekdays: {1, 2, 3, 4, 5});
      expect(HabitEngine.validate(weekdaysOnly, day(5)), CheckInError.notScheduledToday); // Thứ Bảy
    });

    test('Đạt điều kiện duy trì chuỗi: +1 Streak và XP có thưởng chuỗi', () {
      var h = _habit();
      var st = const PlayerStats();
      for (var i = 0; i < 3; i++) {
        final r = _do(h, st, day(i));
        h = r.habit;
        st = r.stats;
      }
      expect(h.currentStreak, 3);
      expect(h.bestStreak, 3);
      expect(st.xp, 10 + 12 + 14);
    });

    test('Chỉ tính ngày phải làm: T2-T6 thì nghỉ cuối tuần không đứt chuỗi', () {
      var h = _habit(weekdays: {1, 2, 3, 4, 5});
      var st = const PlayerStats(freezes: 0);
      final r1 = _do(h, st, day(4)); // Thứ Sáu
      h = r1.habit;
      st = r1.stats;
      final r2 = _do(h, st, day(7)); // Thứ Hai tuần sau
      expect(r2.habit.currentStreak, 2);
      expect(r2.usedFreeze, isFalse);
    });

    test('Bị ngắt quãng, còn Freeze: trừ 1 lượt, giữ nguyên chuỗi cũ, cộng XP', () {
      var h = _habit();
      var st = const PlayerStats(freezes: 1);
      for (var i = 0; i < 3; i++) {
        final r = _do(h, st, day(i));
        h = r.habit;
        st = r.stats;
      }
      final r = _do(h, st, day(5)); // bỏ lỡ 2 ngày
      expect(r.usedFreeze, isTrue);
      expect(r.stats.freezes, 0);
      expect(r.habit.currentStreak, 3);
      expect(r.xpGained, HabitEngine.baseXp);
    });

    test('Bị ngắt quãng, hết Freeze: reset chuỗi về 1, cộng XP cơ bản', () {
      var h = _habit();
      var st = const PlayerStats(freezes: 0);
      for (var i = 0; i < 3; i++) {
        final r = _do(h, st, day(i));
        h = r.habit;
        st = r.stats;
      }
      final r = _do(h, st, day(5));
      expect(r.streakReset, isTrue);
      expect(r.habit.currentStreak, 1);
      expect(r.habit.bestStreak, 3);
      expect(r.xpGained, HabitEngine.baseXp);
    });

    test('Mỗi 7 ngày liên tiếp nhận thêm 1 Freeze (tối đa 3)', () {
      var h = _habit();
      var st = const PlayerStats(freezes: 0);
      for (var i = 0; i < 7; i++) {
        final r = _do(h, st, day(i));
        h = r.habit;
        st = r.stats;
      }
      expect(st.freezes, greaterThanOrEqualTo(1));
    });

    test('Đủ XP thì lên cấp', () {
      final r = _do(_habit(), const PlayerStats(xp: 95), mon);
      expect(r.leveledUp, isTrue);
      expect(r.stats.level, 2);
      expect(PlayerStats.totalXpForLevel(2), 100);
      expect(PlayerStats.totalXpForLevel(3), 300);
    });

    test('Trạng thái chuỗi hiển thị trên Dashboard', () {
      var h = _do(_habit(), const PlayerStats(), mon).habit;
      expect(HabitEngine.streakState(h, mon, const PlayerStats()), StreakState.doneToday);
      expect(HabitEngine.streakState(h, day(1), const PlayerStats()), StreakState.active);
      expect(HabitEngine.streakState(h, day(3), const PlayerStats(freezes: 1)), StreakState.atRiskFreeze);
      expect(HabitEngine.streakState(h, day(3), const PlayerStats(freezes: 0)), StreakState.broken);
      expect(HabitEngine.visibleStreak(h, day(3), const PlayerStats(freezes: 0)), 0);
    });
  });

  group('Gợi ý giờ', () {
    const routine = Routine(wakeMinute: 360, breakfastMinute: 420, lunchMinute: 690, dinnerMinute: 1110);

    test('Thể dục: sau khi dậy, không trùng bữa sáng', () {
      final r = HabitTimeSuggester.suggest(
        category: 'exercise',
        durationMinutes: 30,
        restMinutes: 10,
        weekdays: Habit.allWeekdays,
        routine: routine,
        habits: const [],
        checkIns: const [],
      )!;
      expect(r.reason, SuggestReason.typical);
      expect(r.minute + 30 + 10, lessThanOrEqualTo(420)); // xong trước bữa sáng 7:00
      expect(r.minute, greaterThanOrEqualTo(360));
    });

    test('Không trùng thói quen khác cùng ngày', () {
      final busy = Habit(
          id: 'x', name: 'Gym', category: 'exercise', createdAt: mon, reminderMinute: 390, durationMinutes: 60);
      final r = HabitTimeSuggester.suggest(
        category: 'exercise',
        durationMinutes: 30,
        restMinutes: 0,
        weekdays: Habit.allWeekdays,
        routine: routine,
        habits: [busy],
        checkIns: const [],
      )!;
      final overlap = r.minute < 450 && r.minute + 30 > 390;
      expect(overlap, isFalse);
    });

    test('Ưu tiên giờ người dùng hay check-in', () {
      final h = Habit(id: 'a', name: 'Đọc sách', category: 'study', createdAt: mon);
      final r = HabitTimeSuggester.suggest(
        category: 'study',
        durationMinutes: 30,
        restMinutes: 0,
        weekdays: Habit.allWeekdays,
        routine: routine,
        habits: [h],
        checkIns: [
          for (var i = 0; i < 4; i++)
            CheckIn(id: '$i', habitId: 'a', at: DateTime(2025, 12, 1 + i, 21, 0), xp: 10, streak: i + 1),
        ],
      )!;
      expect(r.reason, SuggestReason.learned);
      expect(r.minute, 21 * 60);
    });
  });

  group('Tìm thói quen mẫu', () {
    test('Bỏ dấu và không cần đúng thứ tự từ', () {
      expect(foldVietnamese('Đá bóng Ở Sân'), 'da bong o san');
      expect(searchTemplates('bong da').map((t) => t.vi), containsAll(['Đá bóng', 'Xem bóng đá']));
      expect(searchTemplates('cau long').first.vi, 'Cầu lông');
      expect(searchTemplates('movie').map((t) => t.vi), contains('Xem phim'));
    });
  });

  group('Tài khoản trên máy', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('Đăng ký, đăng xuất, đăng nhập lại; sai mật khẩu bị từ chối; không lưu mật khẩu thô', () async {
      final repo = LocalRepository();
      await repo.init();
      expect(repo.needsSignIn, isTrue);

      await repo.signUpWithEmail('An@Example.com', 'matkhau123');
      // Đăng ký xong KHÔNG tự đăng nhập: người dùng phải đăng nhập lại.
      expect(repo.needsSignIn, isTrue);
      await repo.signInWithEmail('an@example.com', 'matkhau123');
      expect(repo.needsSignIn, isFalse);
      expect(repo.accountEmail, 'an@example.com');

      await repo.signOut();
      expect(repo.needsSignIn, isTrue);

      await expectLater(
        repo.signInWithEmail('an@example.com', 'sai'),
        throwsA(isA<LocalAuthException>().having((e) => e.code, 'code', LocalAuthError.invalidCredentials)),
      );
      await repo.signInWithEmail('an@example.com', 'matkhau123');
      expect(repo.needsSignIn, isFalse);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('auth.accounts'), isNot(contains('matkhau123')));
    });

    test('Email đã đăng ký thì không đăng ký lại được', () async {
      final repo = LocalRepository();
      await repo.init();
      await repo.signUpWithEmail('a@b.com', '123456');
      await expectLater(repo.signUpWithEmail('a@b.com', '654321'), throwsA(isA<LocalAuthException>()));
    });

    test('Dữ liệu tách riêng theo tài khoản', () async {
      final repo = LocalRepository();
      await repo.init();
      await repo.signUpWithEmail('a@b.com', '123456');
      await repo.signInWithEmail('a@b.com', '123456');
      await repo.saveHabit(Habit(id: '1', name: 'A', createdAt: mon));
      await repo.signOut();
      await repo.signUpWithEmail('c@d.com', '123456');
      await repo.signInWithEmail('c@d.com', '123456');
      expect(await repo.loadHabits(), isEmpty);
      await repo.signOut();
      await repo.signInWithEmail('a@b.com', '123456');
      expect((await repo.loadHabits()).single.name, 'A');
    });
  });

  group('Nhắc thói quen', () {
    test('Nhắc theo giờ đặt, bỏ qua thói quen đã check-in hoặc đã bấm "Bỏ qua hôm nay"', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = LocalRepository();
      await repo.init();
      await repo.continueAsGuest();
      final state = AppState(repo);
      await state.load();
      final settings = AppSettings();
      await settings.load();
      await settings.setReminderLead(10);
      final service = ReminderService(state: state, settings: settings);

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      DateTime at(int minute) => today.add(Duration(minutes: minute));
      await state.saveHabit(Habit(id: 'a', name: 'A', createdAt: today, reminderMinute: 600, durationMinutes: 30));
      await state.saveHabit(Habit(id: 'b', name: 'B', createdAt: today, reminderMinute: 900, durationMinutes: 30));

      expect(service.due(at(580)), isNull); // 9:40, nhắc trước 10 phút -> chưa tới
      expect(service.due(at(592))!.habit!.id, 'a');

      await state.checkIn(state.habitById('a')!, now: at(600));
      expect(service.due(at(605)), isNull);
      expect(service.upcoming(at(605)).first.habit!.id, 'b');

      await service.handleAction(service.due(at(895))!, ReminderService.actionSkip);
      expect(service.due(at(895)), isNull);
    });
  });
}
