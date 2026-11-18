import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/data/sample_places.dart';
import 'package:travel_planner/models/feedback_event.dart';
import 'package:travel_planner/models/plan.dart';
import 'package:travel_planner/models/routine.dart';
import 'package:travel_planner/models/trip_prefs.dart';
import 'package:travel_planner/services/habit_learner.dart';
import 'package:travel_planner/services/travel_recommender.dart';

FeedbackEvent _event(String cat, FeedbackAction a, {int minute = 600, int? rating}) => FeedbackEvent(
      id: '$cat$minute${a.name}${rating ?? ''}',
      mode: PlanKind.travel,
      category: cat,
      startMinute: minute,
      action: a,
      rating: rating,
      createdAt: DateTime(2026),
    );

void _expectNoOverlap(List<PlanItem> items) {
  final sorted = [...items]..sort((a, b) => a.startMinute.compareTo(b.startMinute));
  for (var i = 1; i < sorted.length; i++) {
    expect(sorted[i].startMinute, greaterThanOrEqualTo(sorted[i - 1].endMinute),
        reason: '${sorted[i - 1].title} trùng giờ với ${sorted[i].title}');
  }
}

TravelRecommender _rec(TripPrefs prefs, [HabitLearner? learner]) =>
    TravelRecommender(routine: const Routine(), prefs: prefs, learner: learner ?? HabitLearner([]));

void main() {
  final dalat = samplePlaces.where((p) => p.city == 'Đà Lạt').toList();

  group('HabitLearner (phản hồi khi đi du lịch)', () {
    test('chưa có dữ liệu thì trung lập', () {
      final l = HabitLearner([]);
      expect(l.affinity('nature'), 0);
      expect(l.preferredMinute('culture'), isNull);
    });

    test('hay đi thì thích, hay bỏ qua thì không thích', () {
      final l = HabitLearner([
        for (var i = 0; i < 5; i++) _event('nature', FeedbackAction.done, minute: 450),
        for (var i = 0; i < 5; i++) _event('shopping', FeedbackAction.skipped),
      ]);
      expect(l.affinity('nature'), greaterThan(0.5));
      expect(l.affinity('shopping'), lessThan(-0.5));
      expect(l.preferredMinute('nature'), 450);
    });
  });

  group('TravelRecommender', () {
    const prefs = TripPrefs(interests: {'nature', 'culture'}, trackBudget: true);

    test('lịch nhiều ngày: không trùng giờ, không lặp địa điểm, có bữa ăn, đúng giờ mở cửa', () {
      final plan = _rec(prefs).buildTrip(
          title: 't', city: 'Đà Lạt', startDate: DateTime(2026, 12, 1), days: 3, places: dalat);
      final refs = plan.items.map((i) => i.refId).whereType<String>().toList();
      expect(refs.toSet().length, refs.length);

      for (var d = 0; d < 3; d++) {
        final day = plan.itemsForDay(d);
        _expectNoOverlap(day);
        expect(day.where((i) => i.kind == ItemKind.meal).length, 3);
        final acts = day.where((i) => i.kind == ItemKind.activity).toList();
        expect(acts.length, lessThanOrEqualTo(prefs.maxActivitiesPerDay));
        expect(day.fold(0, (s, i) => s + i.cost), lessThanOrEqualTo(prefs.dailyBudget));
        for (final a in acts) {
          final p = dalat.firstWhere((p) => p.id == a.refId);
          expect(a.startMinute, greaterThanOrEqualTo(p.openMinute));
          expect(a.endMinute, lessThanOrEqualTo(p.closeMinute));
        }
      }
    });

    test('ưu tiên loại địa điểm hợp sở thích', () {
      final plan = _rec(prefs).buildTrip(
          title: 't', city: 'Đà Lạt', startDate: DateTime(2026, 12, 1), days: 1, places: dalat);
      final acts = plan.items.where((i) => i.kind == ItemKind.activity).toList();
      final liked = acts.where((i) => prefs.interests.contains(i.category)).length;
      expect(liked, greaterThan(acts.length / 2));
    });

    test('nhịp thong thả ít điểm hơn nhịp dày đặc', () {
      int count(Pace p) => _rec(prefs.copyWith(pace: p))
          .buildTrip(title: 't', city: 'Đà Lạt', startDate: DateTime(2026, 12, 1), days: 1, places: dalat)
          .items
          .where((i) => i.kind == ItemKind.activity)
          .length;
      expect(count(Pace.relaxed), lessThan(count(Pace.packed)));
    });

    test('không theo dõi chi phí thì không bị giới hạn ngân sách', () {
      const tight = TripPrefs(interests: {'adventure'}, totalBudget: 200000, days: 1);
      final saving = _rec(tight.copyWith(trackBudget: true))
          .buildTrip(title: 't', city: 'Đà Lạt', startDate: DateTime(2026, 12, 1), days: 1, places: dalat);
      final free =
          _rec(tight).buildTrip(title: 't', city: 'Đà Lạt', startDate: DateTime(2026, 12, 1), days: 1, places: dalat);
      expect(saving.totalCost, lessThanOrEqualTo(200000));
      // Thác Datanla (250.000 đ) chỉ được gợi ý khi không giới hạn ngân sách.
      expect(saving.items.any((i) => i.refId == 'dl-datanla'), isFalse);
      expect(free.items.any((i) => i.refId == 'dl-datanla'), isTrue);
    });

    test('quán ăn có địa chỉ cụ thể để Google Maps tìm đúng quán', () {
      for (final p in samplePlaces.where((p) => p.isFood || p.category == 'cafe')) {
        expect(p.address, isNotNull, reason: p.name);
        expect(p.mapsQuery, contains(p.address!));
      }
    });
  });
}
