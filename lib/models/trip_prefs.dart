enum Pace { relaxed, balanced, packed }

/// Tuỳ chọn cho một chuyến đi, chọn ở màn "Chuyến đi mới".
/// Lần chọn gần nhất được nhớ lại để điền sẵn cho chuyến sau.
class TripPrefs {
  const TripPrefs({
    this.interests = const {'nature', 'food', 'culture'},
    this.pace = Pace.balanced,
    this.trackBudget = false,
    this.dailyBudget = 1000000,
  });

  /// Các loại địa điểm yêu thích (key trong `travelCategories`).
  final Set<String> interests;
  final Pace pace;

  /// Chỉ giới hạn ngân sách và hiện chi phí khi người dùng muốn tiết kiệm.
  final bool trackBudget;

  /// Ngân sách vui chơi mỗi ngày (VND).
  final int dailyBudget;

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

  TripPrefs copyWith({Set<String>? interests, Pace? pace, bool? trackBudget, int? dailyBudget}) => TripPrefs(
        interests: interests ?? this.interests,
        pace: pace ?? this.pace,
        trackBudget: trackBudget ?? this.trackBudget,
        dailyBudget: dailyBudget ?? this.dailyBudget,
      );

  Map<String, dynamic> toJson() => {
        'interests': interests.toList(),
        'pace': pace.name,
        'track_budget': trackBudget,
        'daily_budget': dailyBudget,
      };

  factory TripPrefs.fromJson(Map<String, dynamic> j) {
    const d = TripPrefs();
    return TripPrefs(
      interests: (j['interests'] as List?)?.cast<String>().toSet() ?? d.interests,
      pace: Pace.values.asNameMap()[j['pace']] ?? d.pace,
      trackBudget: j['track_budget'] as bool? ?? d.trackBudget,
      dailyBudget: j['daily_budget'] as int? ?? d.dailyBudget,
    );
  }
}
