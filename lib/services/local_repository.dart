import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/vn_places.dart';
import '../models/feedback_event.dart';
import '../models/habit.dart';
import '../models/place.dart';
import '../models/plan.dart';
import '../models/routine.dart';
import '../models/trip_prefs.dart';
import 'local_auth.dart';
import 'repository.dart';

/// Lưu mọi thứ dưới dạng JSON trong SharedPreferences, tách riêng theo tài khoản.
class LocalRepository extends Repository {
  LocalRepository({LocalAuth? auth}) : auth = auth ?? LocalAuth();

  final LocalAuth auth;
  final _changes = StreamController<void>.broadcast();
  String? _accountId;
  String? _email;

  /// Đọc tài khoản đang đăng nhập (gọi một lần khi mở app).
  Future<void> init() async {
    _accountId = await auth.currentId();
    _email = _accountId == null || _accountId == LocalAuth.guestId ? null : await auth.emailOf(_accountId!);
  }

  void _set(String? id, String? email) {
    _accountId = id;
    _email = email;
    _changes.add(null);
  }

  @override
  String get label => 'Lưu trên máy';

  @override
  bool get needsSignIn => _accountId == null;

  @override
  String? get accountEmail => _email;

  bool get isGuest => _accountId == LocalAuth.guestId;

  @override
  Stream<void> get authChanges => _changes.stream;

  @override
  Future<void> signInWithEmail(String email, String password) async {
    final a = await auth.signIn(email, password);
    _set(a.id, a.email);
  }

  @override
  Future<SignUpResult> signUpWithEmail(String email, String password) async {
    await auth.signUp(email, password);
    return SignUpResult.created;
  }

  @override
  bool get supportsGuest => true;

  @override
  Future<void> continueAsGuest() async {
    await auth.continueAsGuest();
    _set(LocalAuth.guestId, null);
  }

  @override
  Future<void> signOut() async {
    await auth.signOut();
    _set(null, null);
  }

  // ---------- Lưu trữ ----------
  String _key(String name) => 'u.${_accountId ?? LocalAuth.guestId}.$name';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<Map<String, dynamic>?> _readObj(String name) async {
    final raw = (await _prefs).getString(_key(name));
    return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> _writeObj(String name, Map<String, dynamic> value) async =>
      (await _prefs).setString(_key(name), jsonEncode(value));

  Future<List<Map<String, dynamic>>> _readList(String name) async {
    final raw = (await _prefs).getString(_key(name));
    return raw == null ? [] : (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<void> _writeList(String name, List<Map<String, dynamic>> list) async =>
      (await _prefs).setString(_key(name), jsonEncode(list));

  Future<void> _upsert(String name, Map<String, dynamic> row) async {
    final list = await _readList(name);
    final i = list.indexWhere((e) => e['id'] == row['id']);
    i >= 0 ? list[i] = row : list.add(row);
    await _writeList(name, list);
  }

  Future<void> _remove(String name, String id) async =>
      _writeList(name, (await _readList(name))..removeWhere((e) => e['id'] == id));

  @override
  Future<Routine?> loadRoutine() async {
    final j = await _readObj('routine');
    return j == null ? null : Routine.fromJson(j);
  }

  @override
  Future<void> saveRoutine(Routine routine) => _writeObj('routine', routine.toJson());

  @override
  Future<TripPrefs?> loadTripPrefs() async {
    final j = await _readObj('trip_prefs');
    return j == null ? null : TripPrefs.fromJson(j);
  }

  @override
  Future<void> saveTripPrefs(TripPrefs prefs) => _writeObj('trip_prefs', prefs.toJson());

  @override
  Future<List<Habit>> loadHabits() async => (await _readList('habits')).map(Habit.fromJson).toList();

  @override
  Future<void> saveHabit(Habit habit) => _upsert('habits', habit.toJson());

  @override
  Future<void> deleteHabit(String id) => _remove('habits', id);

  @override
  Future<List<CheckIn>> loadCheckIns() async => (await _readList('checkins')).map(CheckIn.fromJson).toList();

  @override
  Future<void> addCheckIn(CheckIn checkIn) => _upsert('checkins', checkIn.toJson());

  @override
  Future<PlayerStats> loadStats() async {
    final j = await _readObj('stats');
    return j == null ? const PlayerStats() : PlayerStats.fromJson(j);
  }

  @override
  Future<void> saveStats(PlayerStats stats) => _writeObj('stats', stats.toJson());

  @override
  Future<Set<String>> loadFavorites() async =>
      ((await _prefs).getStringList(_key('favorites')) ?? const []).toSet();

  @override
  Future<List<int>> loadPriceReports(String placeId) async {
    final j = await _readObj('price_reports');
    final v = j?[placeId];
    return v is int ? [v] : const [];
  }

  @override
  Future<void> reportPrice(String placeId, int pricePerPerson) async {
    final j = {...?await _readObj('price_reports'), placeId: pricePerPerson};
    await _writeObj('price_reports', j);
  }

  @override
  Future<void> saveFavorites(Set<String> ids) async =>
      (await _prefs).setStringList(_key('favorites'), ids.toList());

  @override
  Future<List<String>> cities() async => (await loadVnData()).cities;

  @override
  Future<List<Place>> placesInCity(String city) async =>
      (await loadVnData()).places.where((p) => p.city == city).toList();

  @override
  Future<List<Plan>> loadPlans() async => (await _readList('plans')).map(Plan.fromJson).toList();

  @override
  Future<void> savePlan(Plan plan) => _upsert('plans', plan.toJson());

  @override
  Future<void> deletePlan(String id) => _remove('plans', id);

  @override
  Future<List<FeedbackEvent>> loadFeedback() async =>
      (await _readList('feedback')).map(FeedbackEvent.fromJson).toList();

  @override
  Future<void> addFeedback(FeedbackEvent event) => _upsert('feedback', event.toJson());
}
