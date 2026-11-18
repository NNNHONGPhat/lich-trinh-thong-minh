import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../app_state.dart';
import '../l10n/strings.dart';
import '../models/habit.dart';
import '../models/plan.dart';
import '../settings.dart';
import '../utils/format.dart';
import 'habit_engine.dart';

/// Một lần cần nhắc: một thói quen trong một ngày, hoặc một điểm trong chuyến đi.
class ReminderEntry {
  const ReminderEntry({
    required this.key,
    required this.title,
    required this.category,
    required this.start,
    required this.durationMinutes,
    this.habit,
    this.plan,
    this.item,
  });

  /// Khoá duy nhất cho lần nhắc này (thói quen: id@ngày).
  final String key;
  final String title;
  final String category;
  final DateTime start;
  final int durationMinutes;
  final Habit? habit;
  final Plan? plan;
  final PlanItem? item;

  bool get isHabit => habit != null;
  DateTime get end => start.add(Duration(minutes: durationMinutes));
}

/// Nhắc thói quen và lịch trình.
///
/// - Android / iOS: đặt thông báo hệ thống cho 7 ngày tới (kể cả khi đã tắt app),
///   có nút "Check-in" / "Bỏ qua hôm nay" (thói quen) hoặc "Đã làm" / "Bỏ qua" (chuyến đi).
/// - Mọi nền tảng (kể cả web): [due] cho thanh nhắc ngay trong app.
class ReminderService {
  ReminderService({required this.state, required this.settings});

  final AppState state;
  final AppSettings settings;

  static const actionCheckIn = 'checkin';
  static const actionDone = 'done';
  static const actionSkip = 'skip';
  // Kênh mới (v2): mức "khẩn" để hiện cửa sổ bật lên ở đầu màn hình kèm âm báo tin nhắn.
  // Kênh Android không đổi được mức ưu tiên sau khi tạo, nên phải dùng id mới.
  static const _channelId = 'habit_popup_v2';
  // Kênh báo thức riêng: kênh Android không đổi được âm thanh sau khi tạo.
  static const _alarmChannelId = 'plan_alarms';
  static const _habitCategory = 'habit';
  static const _tripCategory = 'trip';
  static const _maxScheduled = 60; // iOS chỉ giữ tối đa 64 thông báo chờ.
  static const _daysAhead = 7;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  Timer? _debounce;

  /// Các lần nhắc người dùng đã bấm "Bỏ qua hôm nay".
  final skipped = <String>{};

  /// Ngôn ngữ của nội dung thông báo.
  S s = const S();

  /// Đã khởi tạo được thông báo hệ thống (false trên web và trong test).
  bool get isReady => _ready;

  bool get supportsSystemNotifications =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> init() async {
    s = S(vi: settings.locale.languageCode != 'en');
    state.onScheduleChanged = scheduleSoon;
    settings.addListener(scheduleSoon);
    if (!supportsSystemNotifications) return;
    try {
      tzdata.initializeTimeZones();
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));

      DarwinNotificationAction act(String id, String title) =>
          DarwinNotificationAction.plain(id, title, options: {DarwinNotificationActionOption.foreground});
      final darwin = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
        notificationCategories: [
          DarwinNotificationCategory(_habitCategory,
              actions: [act(actionCheckIn, s.checkIn), act(actionSkip, s.skipToday)]),
          DarwinNotificationCategory(_tripCategory, actions: [act(actionDone, s.markDone), act(actionSkip, s.markSkip)]),
        ],
      );
      _ready = await _plugin.initialize(
            settings: InitializationSettings(
              android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
              iOS: darwin,
            ),
            onDidReceiveNotificationResponse: _onResponse,
          ) ??
          false;

      final launch = await _plugin.getNotificationAppLaunchDetails();
      final response = launch?.notificationResponse;
      if (launch?.didNotificationLaunchApp == true && response != null) unawaited(_onResponse(response));
    } catch (e) {
      debugPrint('Reminders unavailable: $e');
      _ready = false;
    }
  }

  Future<bool> requestPermission() async {
    if (!_ready) return false;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        final granted = await android.requestNotificationsPermission() ?? false;
        // Nhắc đúng phút (Android 12+) và hiện toàn màn hình khi khoá máy (Android 14+).
        if (!(await android.canScheduleExactNotifications() ?? true)) await android.requestExactAlarmsPermission();
        if (settings.alarmStyle) await android.requestFullScreenIntentPermission();
        scheduleSoon();
        return granted;
      }
      final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) return await ios.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    } catch (e) {
      debugPrint('Permission request failed: $e');
    }
    return false;
  }

  /// Đặt một lần nhắc thử sau 10 giây để người dùng nghe chuông / thấy rung.
  Future<bool> testReminder() async {
    if (!_ready) return false;
    try {
      await _plugin.zonedSchedule(
        id: 999001,
        scheduledDate: tz.TZDateTime.now(tz.local).add(const Duration(seconds: 10)),
        notificationDetails: _details(false),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        title: s.testReminderTitle,
        body: s.testReminderBody,
      );
      return true;
    } catch (e) {
      debugPrint('Test reminder failed: $e');
      return false;
    }
  }

  void scheduleSoon() {
    s = S(vi: settings.locale.languageCode != 'en');
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => unawaited(reschedule()));
  }

  void dispose() {
    _debounce?.cancel();
    settings.removeListener(scheduleSoon);
    if (state.onScheduleChanged == scheduleSoon) state.onScheduleChanged = null;
  }

  static String _habitKey(Habit h, DateTime day) => '${h.id}@${day.toIso8601String().substring(0, 10)}';

  /// Các lần cần nhắc từ bây giờ đến hết [days] ngày tới, theo thứ tự thời gian.
  List<ReminderEntry> upcoming(DateTime now, {int days = 2}) {
    final today = dateOnly(now);
    final out = <ReminderEntry>[];
    for (var i = 0; i < days; i++) {
      final day = today.add(Duration(days: i));
      for (final h in state.habits) {
        if (h.reminderMinute == null || !h.isScheduledOn(day) || h.checkedInOn(day)) continue;
        final key = _habitKey(h, day);
        if (skipped.contains(key)) continue;
        final e = ReminderEntry(
          key: key,
          title: h.name,
          category: h.category,
          start: day.add(Duration(minutes: h.reminderMinute!)),
          durationMinutes: h.durationMinutes,
          habit: h,
        );
        if (e.end.isAfter(now)) out.add(e);
      }
    }
    final until = today.add(Duration(days: days));
    for (final plan in state.plans) {
      for (final item in plan.items) {
        if (!item.isLearnable || item.status != ItemStatus.planned || skipped.contains(item.id)) continue;
        final day = dateOnly(plan.startDate).add(Duration(days: item.dayIndex));
        if (day.isBefore(today) || !day.isBefore(until)) continue;
        final e = ReminderEntry(
          key: item.id,
          title: item.title,
          category: item.category,
          start: day.add(Duration(minutes: item.startMinute)),
          durationMinutes: item.endMinute - item.startMinute,
          plan: plan,
          item: item,
        );
        if (e.end.isAfter(now)) out.add(e);
      }
    }
    out.sort((a, b) => a.start.compareTo(b.start));
    return out;
  }

  /// Lần nhắc đang tới giờ (trong khoảng "nhắc trước" hoặc đang diễn ra).
  ReminderEntry? due(DateTime now, {Set<String> hidden = const {}}) {
    if (!settings.remindersEnabled) return null;
    final lead = Duration(minutes: settings.reminderLead);
    for (final e in upcoming(now)) {
      if (hidden.contains(e.key)) continue;
      if (!now.isBefore(e.start.subtract(lead))) return e;
      return null;
    }
    return null;
  }

  Future<void> reschedule() async {
    if (!_ready) return;
    try {
      await _plugin.cancelAllPendingNotifications();
      if (!settings.remindersEnabled) return;
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final exact = await android?.canScheduleExactNotifications() ?? false;
      final mode = exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle;

      final now = DateTime.now();
      var count = 0;
      for (final e in upcoming(now, days: _daysAhead)) {
        if (count >= _maxScheduled) break;
        final payload = e.isHabit
              ? 'h|${e.habit!.id}|${e.start.toIso8601String().substring(0, 10)}'
              : 'p|${e.plan!.id}|${e.item!.id}';
        final lead = settings.reminderLead;
        // Nhắc trước (nếu chọn) và luôn có một lần nhắc ĐÚNG GIỜ bắt đầu.
        for (final (at, onTime) in [
          if (lead > 0) (e.start.subtract(Duration(minutes: lead)), false),
          (e.start, true),
        ]) {
          if (!at.isAfter(now) || count >= _maxScheduled) continue;
          await _plugin.zonedSchedule(
            id: (onTime ? '${e.key}@start' : e.key).hashCode & 0x7fffffff,
            scheduledDate: tz.TZDateTime.from(at, tz.local),
            notificationDetails: _details(e.isHabit),
            androidScheduleMode: mode,
            title: onTime
                ? s.timeToDo(e.title)
                : '${fmtMinute(e.start.hour * 60 + e.start.minute)} · ${e.title}',
            body: onTime ? _bodyAt(e) : _body(e),
            payload: payload,
          );
          count++;
        }
      }
    } catch (e) {
      debugPrint('Scheduling reminders failed: $e');
    }
  }

  /// Nội dung lần nhắc đúng giờ: thời lượng, nghỉ, chuỗi ngày.
  String _bodyAt(ReminderEntry e) {
    final h = e.habit;
    final parts = [s.duration(e.durationMinutes), if (h != null && h.restMinutes > 0) s.restAfter(h.restMinutes)];
    if (h != null) {
      final streak = HabitEngine.visibleStreak(h, e.start, state.stats);
      if (streak > 0) parts.add(s.keepStreak(streak));
    }
    return parts.join(' · ');
  }

  String _body(ReminderEntry e) {
    final parts = [
      settings.reminderLead == 0 ? s.itsTime : s.startsIn(settings.reminderLead),
      s.duration(e.durationMinutes),
    ];
    final h = e.habit;
    if (h != null && h.restMinutes > 0) parts.add(s.restAfter(h.restMinutes));
    if (h != null) {
      final streak = HabitEngine.visibleStreak(h, e.start, state.stats);
      if (streak > 0) parts.add(s.keepStreak(streak));
    }
    return parts.join(' · ');
  }

  NotificationDetails _details(bool habit) {
    final alarm = settings.alarmStyle;
    return NotificationDetails(
        android: AndroidNotificationDetails(
          alarm ? _alarmChannelId : _channelId,
          alarm ? s.alarmChannel : s.remindersChannel,
          // Mức cao nhất: hiện cửa sổ bật lên (heads-up) ở đầu màn hình kể cả khi đang dùng app khác.
          importance: Importance.max,
          priority: Priority.max,
          visibility: NotificationVisibility.public,
          ticker: s.remindersChannel,
          category: alarm ? AndroidNotificationCategory.alarm : AndroidNotificationCategory.reminder,
          playSound: true,
          // Báo thức: dùng chuông báo thức của máy, phát qua luồng âm thanh báo thức.
          sound: alarm ? const UriAndroidNotificationSound('content://settings/system/alarm_alert') : null,
          audioAttributesUsage: alarm ? AudioAttributesUsage.alarm : AudioAttributesUsage.notification,
          enableVibration: true,
          vibrationPattern: Int64List.fromList(alarm ? [0, 800, 400, 800, 400, 800] : [0, 300, 200, 300]),
          fullScreenIntent: alarm,
          // FLAG_INSISTENT (4): chuông + rung lặp lại cho tới khi người dùng bấm.
          additionalFlags: alarm ? Int32List.fromList([4]) : null,
          autoCancel: true,
          actions: habit
              ? [
                  AndroidNotificationAction(actionCheckIn, s.checkIn, showsUserInterface: true),
                  AndroidNotificationAction(actionSkip, s.skipToday, showsUserInterface: true),
                ]
              : [
                  AndroidNotificationAction(actionDone, s.markDone, showsUserInterface: true),
                  AndroidNotificationAction(actionSkip, s.markSkip, showsUserInterface: true),
                ],
        ),
        iOS: DarwinNotificationDetails(
          categoryIdentifier: habit ? _habitCategory : _tripCategory,
          presentSound: true,
          interruptionLevel: alarm ? InterruptionLevel.timeSensitive : InterruptionLevel.active,
        ),
      );
  }

  Future<void> _onResponse(NotificationResponse response) async {
    final parts = response.payload?.split('|');
    if (parts == null || parts.length != 3) return;
    await _whenLoaded();
    if (parts[0] == 'h') {
      final h = state.habitById(parts[1]);
      if (h == null) return;
      final day = DateTime.parse(parts[2]);
      await handleAction(
        ReminderEntry(key: _habitKey(h, day), title: h.name, category: h.category, start: day, durationMinutes: 0, habit: h),
        response.actionId,
      );
    } else {
      final found = state.findItem(parts[1], parts[2]);
      if (found == null) return;
      await handleAction(
        ReminderEntry(
          key: found.item.id,
          title: found.item.title,
          category: found.item.category,
          start: DateTime.now(),
          durationMinutes: 0,
          plan: found.plan,
          item: found.item,
        ),
        response.actionId,
      );
    }
  }

  /// Xử lý nút bấm (trên thông báo hệ thống hoặc thanh nhắc trong app).
  /// Trả về kết quả check-in nếu có, để giao diện hiện XP / Streak / Level.
  Future<CheckInResult?> handleAction(ReminderEntry e, String? action) async {
    switch (action) {
      case actionCheckIn when e.habit != null:
        if (HabitEngine.validate(state.habitById(e.habit!.id) ?? e.habit!, DateTime.now()) != null) return null;
        return state.checkIn(e.habit!);
      case actionSkip:
        skipped.add(e.key);
        if (e.item != null) await state.setItemStatus(e.plan!, e.item!, ItemStatus.skipped);
        scheduleSoon();
      case actionDone when e.item != null:
        await state.setItemStatus(e.plan!, e.item!, ItemStatus.done);
    }
    return null;
  }

  Future<void> _whenLoaded() async {
    if (state.loaded) return;
    final done = Completer<void>();
    void listener() {
      if (state.loaded && !done.isCompleted) done.complete();
    }

    state.addListener(listener);
    await done.future.timeout(const Duration(seconds: 30), onTimeout: () {});
    state.removeListener(listener);
  }
}

class ReminderScope extends InheritedWidget {
  const ReminderScope({super.key, required this.service, required super.child});

  final ReminderService service;

  static ReminderService of(BuildContext context) => context.getInheritedWidgetOfExactType<ReminderScope>()!.service;

  @override
  bool updateShouldNotify(ReminderScope oldWidget) => service != oldWidget.service;
}
