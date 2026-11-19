import '../models/feedback_event.dart';
import '../models/habit.dart';
import '../models/place.dart';
import '../models/plan.dart';
import '../models/routine.dart';
import '../models/trip_prefs.dart';

enum SignUpResult { created, confirmEmail }

/// Lớp truy cập dữ liệu + đăng nhập. Hai bản cài đặt:
/// [LocalRepository] (tài khoản và dữ liệu trên máy) và
/// [SupabaseRepository] (máy chủ Supabase, đồng bộ nhiều thiết bị).
abstract class Repository {
  /// Tên hiển thị của nguồn dữ liệu.
  String get label;

  // ---------- Đăng nhập ----------
  bool get needsSignIn;
  String? get accountEmail;

  /// Phát sự kiện mỗi khi đăng nhập / đăng xuất.
  Stream<void> get authChanges;

  Future<void> signInWithEmail(String email, String password);

  /// Tạo tài khoản. Không tự đăng nhập: người dùng quay lại màn đăng nhập.
  /// Trả về [SignUpResult.confirmEmail] nếu máy chủ yêu cầu xác nhận email trước.
  Future<SignUpResult> signUpWithEmail(String email, String password);
  Future<void> signOut();

  bool get supportsPasswordReset => false;
  Future<void> resetPassword(String email) => throw UnsupportedError('resetPassword');

  /// Đăng nhập Google / Facebook (chỉ khi có máy chủ).
  bool get supportsSocialSignIn => false;

  /// Dùng thử không cần tài khoản (chỉ bản lưu trên máy).
  bool get supportsGuest => false;
  Future<void> continueAsGuest() => throw UnsupportedError('guest');

  // ---------- Hồ sơ ----------
  Future<Routine?> loadRoutine();
  Future<void> saveRoutine(Routine routine);
  Future<TripPrefs?> loadTripPrefs();
  Future<void> saveTripPrefs(TripPrefs prefs);

  // ---------- Thói quen ----------
  Future<List<Habit>> loadHabits();
  Future<void> saveHabit(Habit habit);
  Future<void> deleteHabit(String id);
  Future<List<CheckIn>> loadCheckIns();
  Future<void> addCheckIn(CheckIn checkIn);
  Future<PlayerStats> loadStats();
  Future<void> saveStats(PlayerStats stats);

  // ---------- Du lịch ----------
  /// Địa điểm người dùng bấm ♥ (lưu lại).
  Future<Set<String>> loadFavorites();
  Future<void> saveFavorites(Set<String> ids);

  /// Giá người dùng báo cho một quán (VND / người), mới nhất trước.
  Future<List<int>> loadPriceReports(String placeId);

  /// Báo giá thực tế đã trả (mỗi người một giá cho mỗi quán; báo lại thì thay giá cũ).
  Future<void> reportPrice(String placeId, int pricePerPerson);
  Future<List<String>> cities();
  Future<List<Place>> placesInCity(String city);
  Future<List<Plan>> loadPlans();
  Future<void> savePlan(Plan plan);
  Future<void> deletePlan(String id);
  Future<List<FeedbackEvent>> loadFeedback();
  Future<void> addFeedback(FeedbackEvent event);
}
