import 'package:flutter/widgets.dart';

import 'data/vn_places.dart';
import 'l10n/strings.dart';
import 'models/feedback_event.dart';
import 'models/habit.dart';
import 'models/place.dart';
import 'models/plan.dart';
import 'models/routine.dart';
import 'models/trip_prefs.dart';
import 'services/habit_engine.dart';
import 'services/habit_learner.dart';
import 'services/repository.dart';
import 'services/travel_recommender.dart';
import 'utils/format.dart';

class AppState extends ChangeNotifier {
  AppState(this.repo);

  final Repository repo;

  /// Gọi mỗi khi thói quen / lịch thay đổi (để đặt lại lịch thông báo).
  void Function()? onScheduleChanged;

  bool loading = false;
  bool loaded = false;

  Routine? routine;
  TripPrefs tripPrefs = const TripPrefs();

  List<Habit> habits = [];
  List<CheckIn> checkIns = [];
  PlayerStats stats = const PlayerStats();

  List<Plan> plans = [];
  List<FeedbackEvent> feedback = [];
  List<String> cities = [];

  /// Địa điểm theo thành phố, nạp sẵn để trang Du lịch hiển thị ngay.
  Map<String, List<Place>> placesByCity = {};

  /// Địa điểm đã lưu (♥).
  Set<String> favorites = {};

  /// Vùng miền của từng điểm đến (north / central / south).
  Map<String, String> regionByCity = {};

  List<String> citiesIn(String region) => [for (final c in cities) if (regionByCity[c] == region) c];

  /// Học từ phản hồi trong chuyến đi (thích / bỏ qua loại địa điểm nào).
  HabitLearner get learner => HabitLearner(feedback);

  Future<void> load() async {
    // Không notify ở đây: load() có thể được gọi trong initState.
    loading = true;
    try {
      routine = await repo.loadRoutine();
      tripPrefs = await repo.loadTripPrefs() ?? const TripPrefs();
      habits = await repo.loadHabits();
      checkIns = await repo.loadCheckIns();
      stats = await repo.loadStats();
      plans = await repo.loadPlans();
      feedback = await repo.loadFeedback();
      cities = await repo.cities();
      placesByCity = {for (final c in cities) c: await repo.placesInCity(c)};
      favorites = await repo.loadFavorites();
      final vn = await loadVnData();
      regionByCity = {for (final c in cities) c: vn.regionOf(c)};
      loaded = true;
      onScheduleChanged?.call();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Xoá dữ liệu trong bộ nhớ (khi đăng xuất / đổi tài khoản).
  void reset() {
    loaded = false;
    routine = null;
    tripPrefs = const TripPrefs();
    habits = [];
    checkIns = [];
    stats = const PlayerStats();
    plans = [];
    feedback = [];
    favorites = {};
    notifyListeners();
  }

  Future<void> signOut() async {
    await repo.signOut();
    reset();
  }

  Future<void> saveRoutine(Routine r) async {
    routine = r;
    notifyListeners();
    await repo.saveRoutine(r);
    onScheduleChanged?.call();
  }

  // ---------- Thói quen ----------

  /// Thói quen phải làm trong ngày [day], theo giờ nhắc (chưa đặt giờ xếp cuối).
  List<Habit> habitsOn(DateTime day) => habits.where((h) => h.isScheduledOn(day)).toList()
    ..sort((a, b) => (a.reminderMinute ?? 9999).compareTo(b.reminderMinute ?? 9999));

  Habit? habitById(String id) => habits.where((h) => h.id == id).firstOrNull;

  Future<void> saveHabit(Habit habit) async {
    habits = [...habits.where((h) => h.id != habit.id), habit];
    notifyListeners();
    onScheduleChanged?.call();
    await repo.saveHabit(habit);
  }

  Future<void> deleteHabit(String id) async {
    habits = habits.where((h) => h.id != id).toList();
    notifyListeners();
    onScheduleChanged?.call();
    await repo.deleteHabit(id);
  }

  /// Check-in theo sơ đồ: kiểm tra hợp lệ -> tính Streak / Freeze / XP / Level
  /// -> lưu -> trả về kết quả để giao diện cập nhật.
  Future<CheckInResult> checkIn(Habit habit, {DateTime? now}) async {
    final current = habitById(habit.id) ?? habit;
    final result = HabitEngine.checkIn(current, stats, now ?? DateTime.now(), checkInId: newId());
    habits = [for (final h in habits) h.id == current.id ? result.habit : h];
    checkIns = [...checkIns, result.checkIn];
    stats = result.stats;
    notifyListeners();
    onScheduleChanged?.call();
    await repo.saveHabit(result.habit);
    await repo.addCheckIn(result.checkIn);
    await repo.saveStats(result.stats);
    return result;
  }

  /// Tỉ lệ hoàn thành trong [days] ngày gần nhất (chỉ tính ngày phải làm).
  double completionRate(Habit h, DateTime now, {int days = 7}) {
    final today = dateOnly(now);
    final done = {
      for (final c in checkIns)
        if (c.habitId == h.id) dateOnly(c.at),
    };
    var due = 0;
    var hit = 0;
    for (var i = 0; i < days; i++) {
      final d = today.subtract(Duration(days: i));
      if (d.isBefore(dateOnly(h.createdAt)) || !h.isScheduledOn(d)) continue;
      due++;
      if (done.contains(d)) hit++;
    }
    return due == 0 ? 0 : hit / due;
  }

  /// Giờ check-in trung bình của một thói quen (cần ít nhất 3 lần).
  int? usualCheckInMinute(Habit h) {
    final m = [
      for (final c in checkIns)
        if (c.habitId == h.id) c.at.hour * 60 + c.at.minute,
    ];
    if (m.length < 3) return null;
    return (m.reduce((a, b) => a + b) / m.length / 5).round() * 5;
  }

  // ---------- Du lịch ----------

  List<Place> get allPlaces => [for (final list in placesByCity.values) ...list];

  Place? placeById(String id) => allPlaces.where((p) => p.id == id).firstOrNull;

  bool isFavorite(String placeId) => favorites.contains(placeId);

  Future<void> toggleFavorite(String placeId) async {
    favorites = {...favorites};
    favorites.contains(placeId) ? favorites.remove(placeId) : favorites.add(placeId);
    notifyListeners();
    await repo.saveFavorites(favorites);
  }

  List<Plan> get travelPlans => plans.where((p) => p.kind == PlanKind.travel).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  Plan? planById(String id) => plans.where((p) => p.id == id).firstOrNull;

  ({Plan plan, PlanItem item})? findItem(String planId, String itemId) {
    final plan = planById(planId);
    final item = plan?.items.where((i) => i.id == itemId).firstOrNull;
    return plan == null || item == null ? null : (plan: plan, item: item);
  }

  Future<Plan> createTrip({
    required String title,
    required String city,
    required DateTime startDate,
    required int days,
    required TripPrefs prefs,
    S s = const S(),
    Plan? replacing,
  }) async {
    tripPrefs = prefs.copyWith(days: days);
    await repo.saveTripPrefs(tripPrefs);
    final places = await repo.placesInCity(city);
    // Ngân sách tổng chia đều cho số ngày người dùng chọn.
    final perTrip = prefs.copyWith(days: days);
    final plan = TravelRecommender(
      routine: routine ?? const Routine(),
      prefs: perTrip,
      learner: learner,
      s: s,
    )
        .buildTrip(title: title, city: city, startDate: startDate, days: days, places: places)
        .copyWith(budget: prefs.trackBudget ? prefs.totalBudget : null);
    // Sửa chuyến cũ: giữ nguyên id và ngày tạo để thay đúng chuyến đó.
    final result = replacing == null
        ? plan
        : Plan(
            id: replacing.id,
            kind: plan.kind,
            title: plan.title,
            startDate: plan.startDate,
            items: plan.items,
            createdAt: replacing.createdAt,
            days: plan.days,
            city: plan.city,
            unscheduled: plan.unscheduled,
            budget: plan.budget,
          );
    await _putPlan(result);
    return result;
  }

  Future<void> _putPlan(Plan plan) async {
    plans = [...plans.where((p) => p.id != plan.id), plan];
    notifyListeners();
    onScheduleChanged?.call();
    await repo.savePlan(plan);
  }

  /// Đổi tên chuyến đi.
  Future<void> renamePlan(Plan plan, String title) => _putPlan(plan.copyWith(title: title));

  /// Khôi phục chuyến đi vừa xoá (nút "Hoàn tác").
  Future<void> restorePlan(Plan plan) => _putPlan(plan);

  // ---------- Điều chỉnh lịch theo thực tế (mưa, kẹt xe, đổi ý) ----------

  /// Loại địa điểm ngoài trời: trời mưa thì nên đổi sang nơi trong nhà.
  static const outdoorCategories = {'nature', 'relax', 'park', 'adventure'};
  static const indoorCategories = {'culture', 'cafe', 'shopping', 'food', 'nightlife'};

  Future<void> _replaceItems(Plan plan, PlanItem Function(PlanItem) change) async {
    final current = planById(plan.id) ?? plan;
    await _putPlan(current.copyWith(items: [for (final i in current.items) change(i)]));
  }

  /// Trễ giờ (kẹt xe, dậy muộn…): dời các mục CHƯA làm của ngày [day], bắt đầu từ
  /// [fromMinute], thêm [delta] phút. Trả về số mục bị đẩy quá nửa đêm (nên bỏ bớt).
  Future<int> shiftDay(Plan plan, int day, int fromMinute, int delta) async {
    var overflow = 0;
    await _replaceItems(plan, (i) {
      if (i.dayIndex != day || i.status != ItemStatus.planned || i.startMinute < fromMinute) return i;
      final start = (i.startMinute + delta).clamp(0, 24 * 60 - 5);
      final end = (i.endMinute + delta).clamp(start + 5, 24 * 60);
      if (i.endMinute + delta > 24 * 60) overflow++;
      return i.copyWith(startMinute: start, endMinute: end);
    });
    return overflow;
  }

  /// Đổi giờ một mục (giữ nguyên thời lượng). [pushNext]: các mục chưa làm phía sau
  /// cùng ngày bị chồng giờ thì lần lượt dời ra sau (cách nhau 5 phút).
  Future<void> moveItem(Plan plan, PlanItem item, int newStart, {bool pushNext = true}) async {
    final current = planById(plan.id) ?? plan;
    final duration = item.endMinute - item.startMinute;
    final start = newStart.clamp(0, 24 * 60 - 5);
    final moved = item.copyWith(startMinute: start, endMinute: (start + duration).clamp(start + 5, 24 * 60));
    final updated = <String, PlanItem>{item.id: moved};
    if (pushNext) {
      var prevEnd = moved.endMinute;
      // Các mục vốn ở SAU mục này (theo giờ cũ) được xếp lại nối tiếp giờ mới.
      final later = current.itemsForDay(item.dayIndex).where((i) => i.id != item.id && i.startMinute >= item.startMinute);
      for (final i in later) {
        if (i.status != ItemStatus.planned || i.startMinute >= prevEnd) {
          prevEnd = i.endMinute > prevEnd ? i.endMinute : prevEnd;
          continue;
        }
        final s = (prevEnd + 5).clamp(0, 24 * 60 - 5);
        final next = i.copyWith(startMinute: s, endMinute: (s + i.endMinute - i.startMinute).clamp(s + 5, 24 * 60));
        updated[i.id] = next;
        prevEnd = next.endMinute;
      }
    }
    await _putPlan(current.copyWith(items: [for (final i in current.items) updated[i.id] ?? i]));
  }

  /// Xoá một mục khỏi lịch.
  Future<void> removeItem(Plan plan, PlanItem item) async {
    final current = planById(plan.id) ?? plan;
    await _putPlan(current.copyWith(items: [for (final i in current.items) if (i.id != item.id) i]));
  }

  PlanItem _itemFor(Place p, int day, int start, {String note = '', ItemKind kind = ItemKind.activity}) => PlanItem(
        id: newId(),
        kind: kind,
        dayIndex: day,
        startMinute: start,
        endMinute: (start + p.durationMinutes).clamp(start + 15, 24 * 60),
        title: p.name,
        category: p.category,
        refId: p.id,
        cost: p.cost,
        note: note,
        mapsQuery: p.mapsQuery,
        priceVerified: p.isVerified,
        costKnown: p.costKnown,
      );

  /// Đổi một điểm sang địa điểm khác, giữ nguyên giờ bắt đầu.
  Future<void> swapItem(Plan plan, PlanItem item, Place place, {String note = ''}) async {
    final next = _itemFor(place, item.dayIndex, item.startMinute, note: note, kind: item.kind);
    await _replaceItems(plan, (i) => i.id == item.id ? next : i);
  }

  /// Thêm một điểm vào ngày [day] lúc [start].
  Future<void> addItem(Plan plan, int day, Place place, int start) async {
    final current = planById(plan.id) ?? plan;
    await _putPlan(current.copyWith(items: [...current.items, _itemFor(place, day, start)]));
  }

  /// Gợi ý địa điểm thay thế cho [item] (hoặc để thêm mới nếu [item] null):
  /// cùng thành phố, chưa có trong chuyến, đang mở cửa lúc đó, gần điểm cũ, nổi bật.
  /// [indoorOnly]: chỉ nơi trong nhà (trời mưa).
  List<Place> alternativesFor(Plan plan, {PlanItem? item, int? atMinute, bool indoorOnly = false}) {
    final city = plan.city;
    if (city == null) return const [];
    final used = {for (final i in plan.items) if (i.refId != null) i.refId!};
    final at = atMinute ?? item?.startMinute ?? 9 * 60;
    final origin = item?.refId == null ? null : placeById(item!.refId!);
    final mealSlot = item?.kind == ItemKind.meal;
    final candidates = [
      for (final p in placesByCity[city] ?? const <Place>[])
        if (!used.contains(p.id) &&
            p.openMinute <= at &&
            p.closeMinute >= at + 30 &&
            (mealSlot ? p.isFood : true) &&
            (!indoorOnly || indoorCategories.contains(p.category)))
          p,
    ];
    double score(Place p) {
      final km = origin == null ? 0.0 : travelMinutes(origin, p) / 3.0;
      final sameKind = item != null && p.category == item.category ? 0.3 : 0.0;
      return p.rank + sameKind - km * 0.05;
    }

    candidates.sort((a, b) => score(b).compareTo(score(a)));
    return candidates.take(12).toList();
  }

  /// Trời mưa: đổi các điểm NGOÀI TRỜI chưa làm của ngày [day] (từ [fromMinute]) sang
  /// nơi trong nhà gần đó. Trả về số điểm đã đổi.
  Future<int> rainSwap(Plan plan, int day, {int fromMinute = 0, String note = ''}) async {
    var current = planById(plan.id) ?? plan;
    var changed = 0;
    for (final i in current.itemsForDay(day)) {
      if (i.status != ItemStatus.planned || i.startMinute < fromMinute || !outdoorCategories.contains(i.category)) {
        continue;
      }
      final alt = alternativesFor(current, item: i, indoorOnly: true).where((p) => !p.isFood).firstOrNull;
      if (alt == null) continue;
      final next = _itemFor(alt, day, i.startMinute, note: note);
      current = current.copyWith(items: [for (final x in current.items) x.id == i.id ? next : x]);
      changed++;
    }
    if (changed > 0) await _putPlan(current);
    return changed;
  }

  Future<void> deletePlan(String id) async {
    plans = plans.where((p) => p.id != id).toList();
    notifyListeners();
    onScheduleChanged?.call();
    await repo.deletePlan(id);
  }

  Future<void> setItemStatus(Plan plan, PlanItem item, ItemStatus status) async {
    final current = planById(plan.id) ?? plan;
    await _putPlan(current.copyWith(
      items: [for (final i in current.items) i.id == item.id ? i.copyWith(status: status) : i],
    ));
    if ((status == ItemStatus.done || status == ItemStatus.skipped) && item.isLearnable) {
      await _record(plan, item, status == ItemStatus.done ? FeedbackAction.done : FeedbackAction.skipped);
    }
  }

  Future<void> rateItem(Plan plan, PlanItem item, int rating) async {
    final current = planById(plan.id) ?? plan;
    await _putPlan(current.copyWith(
      items: [for (final i in current.items) i.id == item.id ? i.copyWith(rating: () => rating) : i],
    ));
    await _record(plan, item, FeedbackAction.rated, rating: rating);
  }

  Future<void> _record(Plan plan, PlanItem item, FeedbackAction action, {int? rating}) async {
    final e = FeedbackEvent(
      id: newId(),
      mode: plan.kind,
      category: item.category,
      startMinute: item.startMinute,
      action: action,
      rating: rating,
      refId: item.refId,
      createdAt: DateTime.now(),
    );
    feedback = [...feedback, e];
    notifyListeners();
    await repo.addFeedback(e);
  }
}

/// Đưa [AppState] xuống cây widget; widget gọi [of] sẽ tự rebuild khi state đổi.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
