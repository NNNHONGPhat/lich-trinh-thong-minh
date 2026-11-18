import 'dart:math';

import '../l10n/strings.dart';
import '../models/feedback_event.dart';
import '../utils/format.dart';

class _CategoryStats {
  int done = 0;
  int skipped = 0;
  int ratingSum = 0;
  int ratingCount = 0;
  final List<int> doneMinutes = [];

  int get samples => done + skipped + ratingCount;
}

/// Học thói quen từ lịch sử phản hồi:
/// - Mức yêu thích từng loại hoạt động (hay làm hay hay bỏ qua, đánh giá cao hay thấp).
/// - Khung giờ người dùng thường thực sự làm từng loại hoạt động.
class HabitLearner {
  HabitLearner(Iterable<FeedbackEvent> events) {
    for (final e in events) {
      final s = _stats.putIfAbsent(e.category, _CategoryStats.new);
      switch (e.action) {
        case FeedbackAction.done:
          s.done++;
          s.doneMinutes.add(e.startMinute);
        case FeedbackAction.skipped:
          s.skipped++;
        case FeedbackAction.rated:
          if (e.rating != null) {
            s.ratingSum += e.rating!;
            s.ratingCount++;
          }
      }
    }
  }

  final Map<String, _CategoryStats> _stats = {};

  int get sampleCount => _stats.values.fold(0, (s, c) => s + c.samples);

  /// Mức yêu thích trong khoảng [-1, 1]; 0 khi chưa đủ dữ liệu.
  double affinity(String category) {
    final s = _stats[category];
    if (s == null || s.samples == 0) return 0;
    // Laplace smoothing: chưa có dữ liệu thì coi tỉ lệ hoàn thành là 50%.
    final completion = (s.done + 1) / (s.done + s.skipped + 2);
    var a = (completion - 0.5) * 2;
    if (s.ratingCount > 0) {
      final r = (s.ratingSum / s.ratingCount - 3) / 2; // sao 1..5 -> -1..1
      a = s.done + s.skipped == 0 ? r : (a + r) / 2;
    }
    final confidence = min(1.0, s.samples / 5);
    return (a * confidence).clamp(-1.0, 1.0);
  }

  /// Giờ người dùng thường hoàn thành loại việc này (cần ít nhất 2 lần).
  int? preferredMinute(String category) {
    final s = _stats[category];
    if (s == null || s.doneMinutes.length < 2) return null;
    final avg = s.doneMinutes.reduce((a, b) => a + b) / s.doneMinutes.length;
    return (avg / 15).round() * 15;
  }

  /// Các nhận xét dễ hiểu để hiển thị cho người dùng.
  List<String> insights([S s = const S()]) {
    final out = <String>[];
    final entries = _stats.entries.toList()
      ..sort((a, b) => b.value.samples.compareTo(a.value.samples));
    for (final e in entries) {
      final label = s.category(e.key);
      final a = affinity(e.key);
      final pref = preferredMinute(e.key);
      if (pref != null) {
        out.add(s.insightTime(label, fmtMinute(pref)));
      }
      if (a >= 0.4) {
        out.add(s.insightLike(label));
      } else if (a <= -0.4) {
        out.add(s.insightDislike(label));
      }
    }
    return out;
  }
}
