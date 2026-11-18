import 'dart:math';

import '../models/habit.dart';
import '../models/routine.dart';
import '../utils/format.dart';

enum CheckInError { notScheduledToday, alreadyCheckedIn }

/// Kết quả một lần check-in (bước "Trả về kết quả mới (Streak, XP, Level)").
class CheckInResult {
  const CheckInResult({
    required this.habit,
    required this.stats,
    required this.checkIn,
    required this.xpGained,
    required this.leveledUp,
    required this.usedFreeze,
    required this.streakReset,
    required this.earnedFreeze,
  });

  final Habit habit;
  final PlayerStats stats;
  final CheckIn checkIn;
  final int xpGained;
  final bool leveledUp;
  final bool usedFreeze;

  /// Chuỗi bị ngắt và không còn Freeze -> bắt đầu lại từ 1.
  final bool streakReset;

  /// Nhận thêm 1 Freeze (mỗi 7 ngày liên tiếp hoặc khi lên cấp).
  final bool earnedFreeze;
}

/// Trạng thái chuỗi để hiển thị trên Dashboard.
enum StreakState { active, doneToday, atRiskFreeze, broken, none }

/// Luật check-in, streak, XP — theo sơ đồ "Check-in Thói quen Hằng ngày".
abstract final class HabitEngine {
  static const baseXp = 10;
  static const maxStreakBonus = 20;
  static const freezeEveryStreak = 7;

  /// Ngày phải làm gần nhất TRƯỚC [day] (null nếu thói quen không có ngày nào).
  static DateTime? previousDue(Habit h, DateTime day) {
    if (h.weekdays.isEmpty) return null;
    var d = dateOnly(day).subtract(const Duration(days: 1));
    for (var i = 0; i < 7; i++) {
      if (h.isScheduledOn(d)) return d;
      d = d.subtract(const Duration(days: 1));
    }
    return null;
  }

  /// Chuỗi còn liền mạch tới hôm nay (lần check-in gần nhất không trễ hơn ngày phải làm trước đó).
  static bool _continues(Habit h, DateTime today) {
    final last = h.lastCheckIn;
    final prev = previousDue(h, today);
    return last != null && prev != null && !dateOnly(last).isBefore(prev);
  }

  static StreakState streakState(Habit h, DateTime now, PlayerStats stats) {
    final today = dateOnly(now);
    if (h.checkedInOn(today)) return StreakState.doneToday;
    if (h.lastCheckIn == null || h.currentStreak == 0) return StreakState.none;
    if (_continues(h, today)) return StreakState.active;
    return stats.freezes > 0 ? StreakState.atRiskFreeze : StreakState.broken;
  }

  /// Chuỗi hiển thị: chuỗi đã ngắt (không còn Freeze) thì coi là 0.
  static int visibleStreak(Habit h, DateTime now, PlayerStats stats) =>
      streakState(h, now, stats) == StreakState.broken ? 0 : h.currentStreak;

  static CheckInError? validate(Habit h, DateTime now) {
    final today = dateOnly(now);
    if (!h.isScheduledOn(today)) return CheckInError.notScheduledToday;
    if (h.checkedInOn(today)) return CheckInError.alreadyCheckedIn;
    return null;
  }

  static CheckInResult checkIn(Habit h, PlayerStats stats, DateTime now, {required String checkInId}) {
    final error = validate(h, now);
    if (error != null) throw StateError(error.name);
    final today = dateOnly(now);

    var streak = h.currentStreak;
    var freezes = stats.freezes;
    var usedFreeze = false;
    var reset = false;
    int xp;

    if (h.lastCheckIn == null) {
      // Lần đầu: bắt đầu chuỗi.
      streak = 1;
      xp = baseXp;
    } else if (_continues(h, today)) {
      // Đạt điều kiện duy trì chuỗi: +1 Streak, cộng XP kèm thưởng chuỗi.
      streak += 1;
      xp = baseXp + min((streak - 1) * 2, maxStreakBonus);
    } else if (freezes > 0) {
      // Bị ngắt nhưng có Freeze Streak: trừ 1 lượt, giữ nguyên chuỗi cũ, cộng XP.
      freezes -= 1;
      usedFreeze = true;
      xp = baseXp;
    } else {
      // Bị ngắt và không có Freeze: reset chuỗi về 1, cộng XP cơ bản.
      streak = 1;
      reset = true;
      xp = baseXp;
    }

    var earnedFreeze = false;
    if (!usedFreeze && streak > 0 && streak % freezeEveryStreak == 0 && freezes < PlayerStats.maxFreezes) {
      freezes += 1;
      earnedFreeze = true;
    }

    final before = stats.level;
    var newStats = stats.copyWith(xp: stats.xp + xp, freezes: freezes);
    final leveledUp = newStats.level > before;
    if (leveledUp && newStats.freezes < PlayerStats.maxFreezes) {
      newStats = newStats.copyWith(freezes: newStats.freezes + 1);
      earnedFreeze = true;
    }

    final updated = h.copyWith(
      currentStreak: streak,
      bestStreak: max(h.bestStreak, streak),
      lastCheckIn: () => today,
      totalCheckIns: h.totalCheckIns + 1,
    );

    return CheckInResult(
      habit: updated,
      stats: newStats,
      checkIn: CheckIn(id: checkInId, habitId: h.id, at: now, xp: xp, streak: streak, usedFreeze: usedFreeze),
      xpGained: xp,
      leveledUp: leveledUp,
      usedFreeze: usedFreeze,
      streakReset: reset,
      earnedFreeze: earnedFreeze,
    );
  }
}

enum SuggestReason { learned, typical, freeSlot }

/// Gợi ý giờ cho một thói quen: ưu tiên giờ người dùng hay thực sự check-in,
/// sau đó là khung giờ thường hợp với loại việc, và luôn tránh giờ ăn / giờ ngủ /
/// các thói quen khác trong cùng ngày.
abstract final class HabitTimeSuggester {
  /// Khung giờ thường gặp cho từng loại thói quen (phút từ 00:00).
  static int? typicalStart(String category, Routine r) => switch (category) {
        'exercise' => r.wakeMinute + 30,
        'health' => r.breakfastMinute + 30,
        'work' => 8 * 60 + 30,
        'study' => 19 * 60 + 30,
        'chore' => r.dinnerMinute + 60,
        'family' => r.dinnerMinute - 30,
        'entertainment' => 20 * 60 + 30,
        'social' => 19 * 60 + 30,
        'shopping' => 17 * 60,
        'personal' => 21 * 60,
        _ => null,
      };

  static ({int minute, SuggestReason reason})? suggest({
    required String category,
    required int durationMinutes,
    required int restMinutes,
    required Set<int> weekdays,
    required Routine routine,
    required List<Habit> habits,
    required List<CheckIn> checkIns,
    String? excludeHabitId,
  }) {
    final busy = <(int, int)>[...routine.mealBlocks];
    for (final h in habits) {
      if (h.id == excludeHabitId || h.reminderMinute == null) continue;
      if (h.weekdays.intersection(weekdays).isEmpty) continue;
      busy.add((h.reminderMinute!, h.reminderMinute! + h.durationMinutes + h.restMinutes));
    }
    final dayStart = routine.wakeMinute;
    final dayEnd = routine.dayEndMinute;
    final span = durationMinutes + restMinutes;
    bool free(int s) => s >= dayStart && s + durationMinutes <= dayEnd && !busy.any((b) => s < b.$2 && s + span > b.$1);

    int? nearestFree(int target) {
      final t = (target / 15).round() * 15;
      for (var d = 0; d <= 24 * 60; d += 15) {
        if (free(t + d)) return t + d;
        if (d > 0 && free(t - d)) return t - d;
      }
      return null;
    }

    // 1. Giờ người dùng hay check-in các thói quen cùng loại.
    final sameCategory = {for (final h in habits) if (h.category == category) h.id};
    final minutes = [
      for (final c in checkIns)
        if (sameCategory.contains(c.habitId)) c.at.hour * 60 + c.at.minute,
    ];
    if (minutes.length >= 3) {
      final avg = minutes.reduce((a, b) => a + b) ~/ minutes.length;
      final m = nearestFree(avg);
      if (m != null) return (minute: m, reason: SuggestReason.learned);
    }

    // 2. Khung giờ thường hợp với loại việc.
    final typical = typicalStart(category, routine);
    if (typical != null) {
      final m = nearestFree(typical);
      if (m != null) return (minute: m, reason: SuggestReason.typical);
    }

    // 3. Khoảng trống đầu tiên trong ngày.
    final m = nearestFree(dayStart + 30);
    return m == null ? null : (minute: m, reason: SuggestReason.freeSlot);
  }
}
