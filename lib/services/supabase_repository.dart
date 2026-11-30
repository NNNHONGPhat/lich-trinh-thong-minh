import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/vn_places.dart';
import '../models/feedback_event.dart';
import '../models/habit.dart';
import '../models/place.dart';
import '../models/plan.dart';
import '../models/routine.dart';
import '../models/trip_prefs.dart';
import 'repository.dart';

/// Đồng bộ dữ liệu với Supabase. Schema nằm ở `supabase/schema.sql`.
/// Row Level Security đảm bảo mỗi người chỉ đọc/ghi được dữ liệu của mình.
class SupabaseRepository extends Repository {
  SupabaseRepository(this.client);

  final SupabaseClient client;

  @override
  String get label => 'Supabase';

  @override
  bool get needsSignIn => client.auth.currentUser == null;

  @override
  String? get accountEmail => client.auth.currentUser?.email;

  @override
  Stream<void> get authChanges => client.auth.onAuthStateChange;

  String get _uid => client.auth.currentUser!.id;

  @override
  Future<void> signInWithEmail(String email, String password) =>
      client.auth.signInWithPassword(email: email.trim(), password: password);

  @override
  Future<SignUpResult> signUpWithEmail(String email, String password) async {
    final res = await client.auth.signUp(email: email.trim(), password: password);
    if (res.session == null) return SignUpResult.confirmEmail;
    // Máy chủ tự đăng nhập luôn: đăng xuất để người dùng đăng nhập lại như mong muốn.
    await client.auth.signOut();
    return SignUpResult.created;
  }

  @override
  bool get supportsPasswordReset => true;

  @override
  Future<void> resetPassword(String email) => client.auth.resetPasswordForEmail(email.trim());

  @override
  Future<void> signOut() => client.auth.signOut();

  /// Deep link đưa người dùng quay lại app sau khi đăng nhập Google.
  /// Phải khai báo trong Supabase > Authentication > URL Configuration > Redirect URLs,
  /// AndroidManifest.xml và ios/Runner/Info.plist.
  static const mobileRedirect = 'io.lichtrinh.app://login-callback';

  @override
  bool get supportsSocialSignIn => true;

  /// Đăng nhập Google qua trang đăng nhập của nhà cung cấp.
  Future<bool> signInWithProvider(OAuthProvider provider) => client.auth.signInWithOAuth(
        provider,
        redirectTo: kIsWeb ? webRedirect(Uri.base) : mobileRedirect,
        authScreenLaunchMode: kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication,
      );

  // ---------- Hồ sơ (bảng profiles, mỗi người một dòng) ----------
  Future<Map<String, dynamic>?> _profile() =>
      client.from('profiles').select().eq('user_id', _uid).maybeSingle();

  Future<void> _patchProfile(Map<String, dynamic> values) =>
      client.from('profiles').upsert({'user_id': _uid, ...values});

  @override
  Future<Routine?> loadRoutine() async {
    final j = (await _profile())?['routine'];
    return j == null ? null : Routine.fromJson(Map<String, dynamic>.from(j as Map));
  }

  @override
  Future<void> saveRoutine(Routine routine) => _patchProfile({'routine': routine.toJson()});

  @override
  Future<TripPrefs?> loadTripPrefs() async {
    final j = (await _profile())?['trip_prefs'];
    return j == null ? null : TripPrefs.fromJson(Map<String, dynamic>.from(j as Map));
  }

  @override
  Future<void> saveTripPrefs(TripPrefs prefs) => _patchProfile({'trip_prefs': prefs.toJson()});

  @override
  Future<PlayerStats> loadStats() async {
    final j = (await _profile())?['stats'];
    return j == null ? const PlayerStats() : PlayerStats.fromJson(Map<String, dynamic>.from(j as Map));
  }

  @override
  Future<void> saveStats(PlayerStats stats) => _patchProfile({'stats': stats.toJson()});

  // ---------- Thói quen ----------
  @override
  Future<List<Habit>> loadHabits() async =>
      (await client.from('habits').select().order('created_at')).map(Habit.fromJson).toList();

  @override
  Future<void> saveHabit(Habit habit) => client.from('habits').upsert({...habit.toJson(), 'user_id': _uid});

  @override
  Future<void> deleteHabit(String id) => client.from('habits').delete().eq('id', id);

  @override
  Future<List<CheckIn>> loadCheckIns() async =>
      (await client.from('habit_checkins').select().order('at')).map(CheckIn.fromJson).toList();

  @override
  Future<void> addCheckIn(CheckIn checkIn) =>
      client.from('habit_checkins').insert({...checkIn.toJson(), 'user_id': _uid});

  // ---------- Du lịch ----------
  @override
  Future<Set<String>> loadFavorites() async =>
      (((await _profile())?['favorites'] as List?) ?? const []).cast<String>().toSet();

  @override
  Future<void> saveFavorites(Set<String> ids) => _patchProfile({'favorites': ids.toList()});

  /// Giá người dùng báo (bảng `price_reports`, mọi người đăng nhập đều đọc được).
  /// Máy chủ chưa có bảng (chưa chạy schema.sql mới) thì coi như chưa có ai báo.
  @override
  Future<List<int>> loadPriceReports(String placeId) async {
    try {
      final rows = await client
          .from('price_reports')
          .select('price')
          .eq('place_id', placeId)
          .order('created_at', ascending: false)
          .limit(50);
      return [for (final r in rows) (r['price'] as num).toInt()];
    } on PostgrestException {
      return const [];
    }
  }

  @override
  Future<void> reportPrice(String placeId, int pricePerPerson) => client.from('price_reports').upsert(
        {'place_id': placeId, 'user_id': _uid, 'price': pricePerPerson},
        onConflict: 'place_id,user_id',
      );

  /// Dùng bảng `places` nếu có dữ liệu, nếu trống thì dùng dữ liệu mẫu.
  Future<List<Place>> _allPlaces() async {
    final rows = await client.from('places').select();
    return rows.isEmpty ? (await loadVnData()).places : rows.map(Place.fromJson).toList();
  }

  @override
  Future<List<String>> cities() async => (await _allPlaces()).map((p) => p.city).toSet().toList()..sort();

  @override
  Future<List<Place>> placesInCity(String city) async =>
      (await _allPlaces()).where((p) => p.city == city).toList();

  @override
  Future<List<Plan>> loadPlans() async =>
      (await client.from('plans').select().order('created_at')).map(Plan.fromJson).toList();

  @override
  Future<void> savePlan(Plan plan) async {
    final row = {...plan.toJson(), 'user_id': _uid};
    try {
      await client.from('plans').upsert(row);
    } on PostgrestException catch (e) {
      // Máy chủ chưa có cột budget (chưa chạy schema.sql mới): lưu phần còn lại.
      if (!row.containsKey('budget') || !e.message.contains('budget')) rethrow;
      await client.from('plans').upsert(row..remove('budget'));
    }
  }

  @override
  Future<void> deletePlan(String id) => client.from('plans').delete().eq('id', id);

  @override
  Future<List<FeedbackEvent>> loadFeedback() async =>
      (await client.from('feedback_events').select()).map(FeedbackEvent.fromJson).toList();

  @override
  Future<void> addFeedback(FeedbackEvent event) =>
      client.from('feedback_events').insert({...event.toJson(), 'user_id': _uid});
}

/// Địa chỉ quay về sau khi đăng nhập Google trên web: đúng trang app đang mở, bỏ ?query và #fragment.
String webRedirect(Uri base) => base.replace(query: '', fragment: '').toString().replaceAll(RegExp(r'[?#]+$'), '');
