/// Nhịp sinh hoạt hằng ngày của người dùng. Mọi mốc giờ tính bằng phút từ 00:00.
///
/// Dùng để gợi ý giờ cho thói quen mới (tránh giờ ăn, giờ ngủ) và để xếp
/// lịch du lịch theo đúng giờ dậy / giờ ăn quen thuộc.
class Routine {
  const Routine({
    this.wakeMinute = 6 * 60 + 30,
    this.sleepMinute = 23 * 60,
    this.breakfastMinute = 7 * 60,
    this.lunchMinute = 11 * 60 + 30,
    this.dinnerMinute = 18 * 60 + 30,
  });

  final int wakeMinute;
  final int sleepMinute;
  final int breakfastMinute;
  final int lunchMinute;
  final int dinnerMinute;

  /// Mốc kết thúc ngày; nếu ngủ sau nửa đêm thì coi như 24:00.
  int get dayEndMinute => sleepMinute <= wakeMinute ? 24 * 60 : sleepMinute;

  /// Các khoảng bận cố định trong ngày (bữa ăn).
  List<(int, int)> get mealBlocks => [
        (breakfastMinute, breakfastMinute + 30),
        (lunchMinute, lunchMinute + 60),
        (dinnerMinute, dinnerMinute + 60),
      ];

  Routine copyWith({
    int? wakeMinute,
    int? sleepMinute,
    int? breakfastMinute,
    int? lunchMinute,
    int? dinnerMinute,
  }) =>
      Routine(
        wakeMinute: wakeMinute ?? this.wakeMinute,
        sleepMinute: sleepMinute ?? this.sleepMinute,
        breakfastMinute: breakfastMinute ?? this.breakfastMinute,
        lunchMinute: lunchMinute ?? this.lunchMinute,
        dinnerMinute: dinnerMinute ?? this.dinnerMinute,
      );

  Map<String, dynamic> toJson() => {
        'wake_minute': wakeMinute,
        'sleep_minute': sleepMinute,
        'breakfast_minute': breakfastMinute,
        'lunch_minute': lunchMinute,
        'dinner_minute': dinnerMinute,
      };

  factory Routine.fromJson(Map<String, dynamic> j) {
    const d = Routine();
    return Routine(
      wakeMinute: j['wake_minute'] as int? ?? d.wakeMinute,
      sleepMinute: j['sleep_minute'] as int? ?? d.sleepMinute,
      breakfastMinute: j['breakfast_minute'] as int? ?? d.breakfastMinute,
      lunchMinute: j['lunch_minute'] as int? ?? d.lunchMinute,
      dinnerMinute: j['dinner_minute'] as int? ?? d.dinnerMinute,
    );
  }
}
