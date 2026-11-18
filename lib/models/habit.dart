import '../utils/format.dart';

/// Một thói quen người dùng muốn duy trì (chạy bộ, học tiếng Anh, uống thuốc…).
class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.createdAt,
    this.category = 'personal',
    this.weekdays = allWeekdays,
    this.reminderMinute,
    this.durationMinutes = 30,
    this.restMinutes = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.lastCheckIn,
    this.totalCheckIns = 0,
  });

  static const allWeekdays = {1, 2, 3, 4, 5, 6, 7};

  final String id;
  final String name;
  final String category;

  /// Tần suất: các ngày trong tuần phải làm (1 = Thứ Hai … 7 = Chủ Nhật).
  final Set<int> weekdays;

  /// Giờ nhắc / giờ bắt đầu (phút từ 00:00). Null = không nhắc.
  final int? reminderMinute;

  /// Người dùng tự chọn: làm trong bao lâu và nghỉ bao lâu sau đó.
  final int durationMinutes;
  final int restMinutes;

  /// Chuỗi ngày liên tiếp hiện tại / dài nhất (tính theo ngày phải làm).
  final int currentStreak;
  final int bestStreak;

  /// Ngày check-in gần nhất (không có giờ).
  final DateTime? lastCheckIn;
  final int totalCheckIns;
  final DateTime createdAt;

  bool get isDaily => weekdays.length == 7;

  bool isScheduledOn(DateTime day) => weekdays.contains(day.weekday);

  bool checkedInOn(DateTime day) => lastCheckIn != null && sameDay(lastCheckIn!, day);

  /// Giờ kết thúc (chưa tính thời gian nghỉ).
  int? get endMinute => reminderMinute == null ? null : reminderMinute! + durationMinutes;

  Habit copyWith({
    String? name,
    String? category,
    Set<int>? weekdays,
    int? Function()? reminderMinute,
    int? durationMinutes,
    int? restMinutes,
    int? currentStreak,
    int? bestStreak,
    DateTime? Function()? lastCheckIn,
    int? totalCheckIns,
  }) =>
      Habit(
        id: id,
        createdAt: createdAt,
        name: name ?? this.name,
        category: category ?? this.category,
        weekdays: weekdays ?? this.weekdays,
        reminderMinute: reminderMinute != null ? reminderMinute() : this.reminderMinute,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        restMinutes: restMinutes ?? this.restMinutes,
        currentStreak: currentStreak ?? this.currentStreak,
        bestStreak: bestStreak ?? this.bestStreak,
        lastCheckIn: lastCheckIn != null ? lastCheckIn() : this.lastCheckIn,
        totalCheckIns: totalCheckIns ?? this.totalCheckIns,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'weekdays': weekdays.toList()..sort(),
        'reminder_minute': reminderMinute,
        'duration_minutes': durationMinutes,
        'rest_minutes': restMinutes,
        'current_streak': currentStreak,
        'best_streak': bestStreak,
        'last_check_in': lastCheckIn?.toIso8601String().substring(0, 10),
        'total_check_ins': totalCheckIns,
        'created_at': createdAt.toIso8601String(),
      };

  factory Habit.fromJson(Map<String, dynamic> j) => Habit(
        id: j['id'] as String,
        name: j['name'] as String,
        category: j['category'] as String? ?? 'personal',
        weekdays: ((j['weekdays'] as List?) ?? allWeekdays.toList()).map((e) => (e as num).toInt()).toSet(),
        reminderMinute: j['reminder_minute'] as int?,
        durationMinutes: j['duration_minutes'] as int? ?? 30,
        restMinutes: j['rest_minutes'] as int? ?? 0,
        currentStreak: j['current_streak'] as int? ?? 0,
        bestStreak: j['best_streak'] as int? ?? 0,
        lastCheckIn: j['last_check_in'] == null ? null : DateTime.parse(j['last_check_in'] as String),
        totalCheckIns: j['total_check_ins'] as int? ?? 0,
        createdAt: DateTime.parse(j['created_at'] as String),
      );
}

/// Một lần check-in (Habit_ID + Timestamp như sơ đồ).
class CheckIn {
  const CheckIn({
    required this.id,
    required this.habitId,
    required this.at,
    required this.xp,
    required this.streak,
    this.usedFreeze = false,
  });

  final String id;
  final String habitId;
  final DateTime at;
  final int xp;
  final int streak;
  final bool usedFreeze;

  Map<String, dynamic> toJson() => {
        'id': id,
        'habit_id': habitId,
        'at': at.toIso8601String(),
        'xp': xp,
        'streak': streak,
        'used_freeze': usedFreeze,
      };

  factory CheckIn.fromJson(Map<String, dynamic> j) => CheckIn(
        id: j['id'] as String,
        habitId: j['habit_id'] as String,
        at: DateTime.parse(j['at'] as String).toLocal(),
        xp: j['xp'] as int? ?? 0,
        streak: j['streak'] as int? ?? 0,
        usedFreeze: j['used_freeze'] as bool? ?? false,
      );
}

/// Điểm kinh nghiệm, cấp độ và vật phẩm "Freeze Streak" của người dùng.
class PlayerStats {
  const PlayerStats({this.xp = 0, this.freezes = 1});

  final int xp;

  /// Số lượt "Đóng băng chuỗi": giữ chuỗi khi lỡ một ngày.
  final int freezes;

  static const maxFreezes = 3;

  /// Cấp n cần thêm 100·n XP để lên cấp n+1 (100, 200, 300…).
  static int totalXpForLevel(int level) => 50 * (level - 1) * level;

  int get level {
    var l = 1;
    while (xp >= totalXpForLevel(l + 1)) {
      l++;
    }
    return l;
  }

  int get xpIntoLevel => xp - totalXpForLevel(level);
  int get xpForNextLevel => totalXpForLevel(level + 1) - totalXpForLevel(level);
  double get levelProgress => xpIntoLevel / xpForNextLevel;

  PlayerStats copyWith({int? xp, int? freezes}) =>
      PlayerStats(xp: xp ?? this.xp, freezes: freezes ?? this.freezes);

  Map<String, dynamic> toJson() => {'xp': xp, 'freezes': freezes};

  factory PlayerStats.fromJson(Map<String, dynamic> j) =>
      PlayerStats(xp: j['xp'] as int? ?? 0, freezes: j['freezes'] as int? ?? 1);
}
