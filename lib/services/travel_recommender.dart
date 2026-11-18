import 'dart:math';

import '../l10n/strings.dart';
import '../models/place.dart';
import '../models/routine.dart';
import '../models/trip_prefs.dart';
import '../models/plan.dart';
import '../utils/format.dart';
import 'habit_learner.dart';

/// Làm tròn lên bội số 5 phút cho lịch dễ đọc.
int _ceil5(int m) => (m + 4) ~/ 5 * 5;

/// Thời gian di chuyển ước tính giữa hai điểm (xe máy/taxi trong thành phố).
int travelMinutes(Place a, Place b) {
  const r = 6371.0;
  double rad(double d) => d * pi / 180;
  final dLat = rad(b.lat - a.lat);
  final dLng = rad(b.lng - a.lng);
  final h = sin(dLat / 2) * sin(dLat / 2) +
      cos(rad(a.lat)) * cos(rad(b.lat)) * sin(dLng / 2) * sin(dLng / 2);
  final km = 2 * r * asin(sqrt(h));
  // Đường thực tế dài hơn đường chim bay ~1.3 lần, tốc độ trung bình ~25 km/h.
  return max(5, (km * 1.3 / 25 * 60).round() + 5);
}

/// Gợi ý lịch trình du lịch nhiều ngày.
///
/// Thuật toán tham lam theo từng ngày: tại mỗi thời điểm chọn địa điểm có
/// điểm cao nhất (hợp sở thích + đánh giá + thói quen đã học + ngân sách),
/// trừ điểm theo thời gian di chuyển và thời gian chờ mở cửa; tự chèn bữa ăn
/// đúng giờ người dùng quen ăn, ưu tiên quán gần vị trí hiện tại.
class TravelRecommender {
  TravelRecommender({required this.routine, required this.prefs, required this.learner, this.s = const S()});

  final Routine routine;
  final TripPrefs prefs;
  final HabitLearner learner;
  final S s;

  Plan buildTrip({
    required String title,
    required String city,
    required DateTime startDate,
    required int days,
    required List<Place> places,
  }) {
    final used = <String>{};
    final items = <PlanItem>[];
    for (var d = 0; d < days; d++) {
      items.addAll(_planDay(d, places, used));
    }
    return Plan(
      id: newId(),
      kind: PlanKind.travel,
      title: title,
      startDate: dateOnly(startDate),
      days: days,
      city: city,
      items: items,
      createdAt: DateTime.now(),
    );
  }

  /// Điểm cơ bản của một địa điểm trong [0, 1].
  double baseScore(Place p) {
    final interest = prefs.interests.contains(p.category) ? 1.0 : 0.25;
    final rating = p.rank;
    final affinity = (learner.affinity(p.category) + 1) / 2;
    final share = !prefs.trackBudget
        ? 0.0
        : prefs.dailyBudget <= 0
            ? 1.0
            : p.cost / prefs.dailyBudget;
    final budgetFit = share <= 0.25 ? 1.0 : (1 - share).clamp(0.0, 1.0);
    return 0.4 * interest + 0.25 * rating + 0.2 * affinity + 0.15 * budgetFit;
  }

  List<PlanItem> _planDay(int day, List<Place> all, Set<String> used) {
    final out = <PlanItem>[];
    final end = min(routine.dayEndMinute - 60, 23 * 60);
    // Không theo dõi chi phí -> không giới hạn ngân sách.
    var budget = prefs.trackBudget ? prefs.dailyBudget : 1 << 40;
    var activities = 0;
    // Quán cà phê, chợ, công viên: tối đa 1 mỗi loại mỗi ngày (tránh cả buổi toàn quán cà phê).
    final perDay = <String, int>{};
    Place? here;
    var lunchDone = false;
    var dinnerDone = false;

    // Bữa sáng gần nơi ở, không cần chọn quán.
    final breakfast = max(routine.breakfastMinute, routine.wakeMinute);
    out.add(PlanItem(
      id: newId(),
      dayIndex: day,
      startMinute: breakfast,
      endMinute: breakfast + 30,
      title: s.breakfast,
      category: 'meal',
      kind: ItemKind.meal,
      note: s.mealUsual,
    ));
    var t = max(breakfast + 30, routine.wakeMinute + 60);

    while (t < end) {
      if (!lunchDone && t >= routine.lunchMinute - 30) {
        final r = _addMeal(day, s.lunch, t, here, all, used, budget);
        out.add(r.item);
        here = r.place ?? here;
        budget -= r.item.cost;
        t = r.item.endMinute + 10;
        lunchDone = true;
        continue;
      }
      if (!dinnerDone && t >= routine.dinnerMinute - 30) {
        final r = _addMeal(day, s.dinner, t, here, all, used, budget);
        out.add(r.item);
        here = r.place ?? here;
        budget -= r.item.cost;
        t = r.item.endMinute + 10;
        dinnerDone = true;
        continue;
      }

      final nextMeal = !lunchDone
          ? routine.lunchMinute
          : !dinnerDone
              ? routine.dinnerMinute
              : end;

      if (activities >= prefs.maxActivitiesPerDay) {
        if (nextMeal < end) {
          t = max(t, nextMeal - 30);
          continue;
        }
        break;
      }

      Place? best;
      var bestScore = double.negativeInfinity;
      var bestStart = 0;
      var bestTravel = 0;
      for (final p in all) {
        if (used.contains(p.id) || p.isFood) continue;
        if (_oncePerDay.contains(p.category) && (perDay[p.category] ?? 0) >= 1) continue;
        if (p.cost > budget) continue;
        final travel = here == null ? 0 : travelMinutes(here, p);
        final arrive = t + travel;
        final start = _ceil5(max(arrive, p.openMinute));
        final finish = start + p.durationMinutes;
        if (finish > p.closeMinute || finish > end) continue;
        // Không để hoạt động lấn quá 30 phút vào giờ ăn.
        if (nextMeal < end && finish > nextMeal + 30) continue;

        var s = baseScore(p) - travel / 120 - (start - arrive) / 180;
        final pref = learner.preferredMinute(p.category);
        if (pref != null && (start - pref).abs() <= 90) s += 0.1;
        if (s > bestScore) {
          bestScore = s;
          best = p;
          bestStart = start;
          bestTravel = travel;
        }
      }

      if (best == null) {
        // Không còn chỗ nào vừa trước bữa ăn: nhảy tới giờ ăn hoặc kết thúc ngày.
        if (nextMeal < end && t < nextMeal - 30) {
          t = nextMeal - 30;
          continue;
        }
        break;
      }

      used.add(best.id);
      budget -= best.cost;
      activities++;
      perDay[best.category] = (perDay[best.category] ?? 0) + 1;
      out.add(PlanItem(
        id: newId(),
        dayIndex: day,
        startMinute: bestStart,
        endMinute: bestStart + best.durationMinutes,
        title: best.name,
        category: best.category,
        refId: best.id,
        cost: best.cost,
        note: _reason(best, bestTravel, here == null),
        mapsQuery: best.mapsQuery,
        priceVerified: best.isVerified,
        costKnown: best.costKnown,
      ));
      here = best;
      t = bestStart + best.durationMinutes + prefs.restBetweenActivities;
    }
    return out;
  }

  ({PlanItem item, Place? place}) _addMeal(
    int day,
    String label,
    int t,
    Place? here,
    List<Place> all,
    Set<String> used,
    int budget,
  ) {
    Place? best;
    var bestScore = double.negativeInfinity;
    var bestStart = t;
    for (final p in all) {
      if (!p.isFood || used.contains(p.id) || p.cost > budget) continue;
      final travel = here == null ? 0 : travelMinutes(here, p);
      final start = _ceil5(max(t + travel, p.openMinute));
      if (start - t > 45 || start + p.durationMinutes > p.closeMinute) continue;
      // Bữa chính: tránh quán chè / tráng miệng / quán nước / cà phê.
      final s = baseScore(p) - travel / 60 - (_isSnackSpot(p) ? 0.8 : 0);
      if (s > bestScore) {
        bestScore = s;
        best = p;
        bestStart = start;
      }
    }
    if (best == null) {
      return (
        item: PlanItem(
          id: newId(),
          dayIndex: day,
          startMinute: t,
          endMinute: t + 60,
          title: s.mealNearby(label),
          category: 'meal',
          kind: ItemKind.meal,
          note: s.mealUsual,
        ),
        place: null,
      );
    }
    used.add(best.id);
    return (
      item: PlanItem(
        id: newId(),
        dayIndex: day,
        startMinute: bestStart,
        endMinute: bestStart + best.durationMinutes,
        title: '$label: ${best.name}',
        category: 'meal',
        kind: ItemKind.meal,
        refId: best.id,
        cost: best.cost,
        note: s.nearPrev,
        mapsQuery: best.mapsQuery,
        priceVerified: best.isVerified,
        costKnown: best.costKnown,
      ),
      place: best,
    );
  }

  String _reason(Place p, int travel, bool firstOfDay) {
    final parts = <String>[];
    if (prefs.interests.contains(p.category)) {
      parts.add(s.matchesInterest(s.category(p.category)));
    }
    if (learner.affinity(p.category) >= 0.3) parts.add(s.youLikeThis);
    if (!firstOfDay) parts.add(s.travelMin(travel));
    return parts.join(' · ');
  }
}

/// Loại địa điểm chỉ nên xuất hiện tối đa 1 lần mỗi ngày.
const _oncePerDay = {'cafe', 'shopping', 'park'};

final _snack = RegExp(r'dessert|ice_cream|cake|juice|bubble_tea|coffee|tea\b', caseSensitive: false);
final _snackName = RegExp(r'\bchè\b|cà phê|coffee|cafe|café|kem|trà sữa|sinh tố|bakery|tiệm bánh', caseSensitive: false);

/// Quán ăn vặt / đồ uống: không hợp cho bữa trưa, bữa tối.
bool _isSnackSpot(Place p) =>
    (p.cuisine != null && _snack.hasMatch(p.cuisine!) && !RegExp('vietnamese|noodle|rice|regional').hasMatch(p.cuisine!)) ||
    _snackName.hasMatch(p.name);
