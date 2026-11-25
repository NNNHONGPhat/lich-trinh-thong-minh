import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_planner/app_state.dart';
import 'package:travel_planner/models/plan.dart';
import 'package:travel_planner/models/trip_prefs.dart';
import 'package:travel_planner/services/local_repository.dart';

Future<(AppState, Plan)> _trip({String city = 'Đà Lạt', int days = 1}) async {
  SharedPreferences.setMockInitialValues({});
  final repo = LocalRepository();
  await repo.init();
  await repo.continueAsGuest();
  final state = AppState(repo);
  await state.load();
  final plan = await state.createTrip(
    title: 'Thử',
    city: city,
    startDate: DateTime(2030, 6, 1),
    days: days,
    prefs: const TripPrefs(interests: {'nature', 'culture', 'relax'}),
  );
  return (state, plan);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Trễ giờ: các điểm chưa đi dời thêm 30 phút, điểm đã xong giữ nguyên', () async {
    final (state, plan) = await _trip();
    final items = plan.itemsForDay(0);
    final first = items.firstWhere((i) => i.isLearnable);
    await state.setItemStatus(plan, first, ItemStatus.done);
    await state.shiftDay(plan, 0, 0, 30);
    final after = {for (final i in state.planById(plan.id)!.items) i.id: i};
    expect(after[first.id]!.startMinute, first.startMinute);
    for (final i in items.where((i) => i.id != first.id)) {
      expect(after[i.id]!.startMinute, (i.startMinute + 30).clamp(0, 24 * 60 - 5), reason: i.title);
    }
  });

  test('Đổi giờ một điểm thì các điểm phía sau bị chồng giờ được dời theo', () async {
    final (state, plan) = await _trip();
    final items = plan.itemsForDay(0);
    final a = items[1];
    await state.moveItem(plan, a, a.startMinute + 60);
    final now = state.planById(plan.id)!.itemsForDay(0);
    for (var i = 0; i + 1 < now.length; i++) {
      expect(now[i].endMinute, lessThanOrEqualTo(now[i + 1].startMinute + 1), reason: '${now[i].title} chồng ${now[i + 1].title}');
    }
  });

  test('Trời mưa: điểm ngoài trời đổi sang nơi trong nhà, không trùng điểm đã có', () async {
    final (state, plan) = await _trip();
    bool outdoor(PlanItem i) => i.status == ItemStatus.planned && AppState.outdoorCategories.contains(i.category);
    final before = plan.itemsForDay(0).where(outdoor).length;
    final changed = await state.rainSwap(plan, 0, note: 'mưa');
    final now = state.planById(plan.id)!;
    expect(changed, greaterThan(0));
    expect(now.itemsForDay(0).where(outdoor).length, before - changed);
    final refs = [for (final i in now.items) if (i.refId != null) i.refId];
    expect(refs.toSet().length, refs.length);
  });

  test('Sửa chuyến: giữ id, đổi điểm đến và số ngày', () async {
    final (state, plan) = await _trip();
    final edited = await state.createTrip(
      replacing: plan,
      title: plan.title,
      city: 'Hội An',
      startDate: plan.startDate,
      days: 2,
      prefs: const TripPrefs(interests: {'culture'}),
    );
    expect(edited.id, plan.id);
    expect(state.planById(plan.id)!.city, 'Hội An');
    expect(state.planById(plan.id)!.days, 2);
    expect(state.plans.where((p) => p.id == plan.id).length, 1);
  });
}
