enum Pace { relaxed, balanced, packed }

/// Tuỳ chọn cho một chuyến đi, chọn ở màn "Chuyến đi mới".
/// Lần chọn gần nhất được nhớ lại để điền sẵn cho chuyến sau.
class TripPrefs {
  const TripPrefs({
    this.interests = const {'nature', 'food', 'culture'},
    this.pace = Pace.balanced,
    this.trackBudget = false,
    this.totalBudget = 3000000,
    this.days = 2,
  });

  /// Các loại địa điểm yêu thích (key trong `travelCategories`).
  final Set<String> interests;
  final Pace pace;

  /// Chỉ giới hạn ngân sách và hiện chi phí khi người dùng muốn tiết kiệm.
  final bool trackBudget;

  /// Tổng ngân sách cả chuyến (VND) người dùng tự nhập.
  final int totalBudget;

  /// Số ngày đi (người dùng tự nhập).
  final int days;

  /// Ngân sách chia đều cho mỗi ngày — dùng khi xếp lịch.
  int get dailyBudget => totalBudget ~/ (days < 1 ? 1 : days);

  int get maxActivitiesPerDay => switch (pace) {
        Pace.relaxed => 3,
        Pace.balanced => 5,
        Pace.packed => 7,
      };

  /// Thời gian nghỉ giữa hai điểm tham quan.
  int get restBetweenActivities => switch (pace) {
        Pace.relaxed => 30,
        Pace.balanced => 15,
        Pace.packed => 5,
      };

  TripPrefs copyWith({Set<String>? interests, Pace? pace, bool? trackBudget, int? totalBudget, int? days}) =>
      TripPrefs(
        interests: interests ?? this.interests,
        pace: pace ?? this.pace,
        trackBudget: trackBudget ?? this.trackBudget,
        totalBudget: totalBudget ?? this.totalBudget,
        days: days ?? this.days,
      );

  Map<String, dynamic> toJson() => {
        'interests': interests.toList(),
        'pace': pace.name,
        'track_budget': trackBudget,
        'total_budget': totalBudget,
        'days': days,
      };

  factory TripPrefs.fromJson(Map<String, dynamic> j) {
    const d = TripPrefs();
    final days = (j['days'] as num?)?.toInt() ?? d.days;
    // Bản cũ lưu ngân sách theo ngày: đổi sang tổng cả chuyến.
    final oldDaily = (j['daily_budget'] as num?)?.toInt();
    return TripPrefs(
      interests: (j['interests'] as List?)?.cast<String>().toSet() ?? d.interests,
      pace: Pace.values.asNameMap()[j['pace']] ?? d.pace,
      trackBudget: j['track_budget'] as bool? ?? d.trackBudget,
      totalBudget: (j['total_budget'] as num?)?.toInt() ?? (oldDaily != null ? oldDaily * days : d.totalBudget),
      days: days,
    );
  }
}
