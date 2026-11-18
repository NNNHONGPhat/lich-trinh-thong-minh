import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../models/habit.dart';
import '../services/habit_engine.dart';
import '../ui/category_style.dart';
import '../ui/check_in_feedback.dart';
import '../utils/format.dart';
import 'habit_editor_screen.dart';

/// Tab "Hằng ngày": Dashboard thói quen hôm nay theo sơ đồ check-in.
class HabitsDashboard extends StatelessWidget {
  const HabitsDashboard({super.key});

  static Future<void> openEditor(BuildContext context, [Habit? habit]) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => HabitEditorScreen(habit: habit)),
      );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final today = state.habitsOn(now);
    final others = state.habits.where((h) => !h.isScheduledOn(now)).toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    final done = today.where((h) => h.checkedInOn(now)).length;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 112),
          children: [
            Text(
              '${s.weekday(now)}, ${fmtDate(now)}'.toUpperCase(),
              style: text.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(s.greeting(now.hour), style: text.headlineMedium),
            const SizedBox(height: 16),
            const _PlayerCard(),
            const SizedBox(height: 28),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: Text(s.todayHabits, style: text.titleLarge)),
                if (today.isNotEmpty)
                  Text(
                    done == today.length ? s.allDoneToday : s.doneCount(done, today.length),
                    style: text.labelLarge?.copyWith(color: scheme.primary, fontWeight: FontWeight.w800),
                  ),
              ],
            ),
            if (today.isNotEmpty) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: done / today.length,
                  minHeight: 6,
                  backgroundColor: scheme.surfaceContainerHigh,
                  color: scheme.tertiary,
                ),
              ),
            ],
            const SizedBox(height: 14),
            if (state.habits.isEmpty)
              _EmptyHabits(onCreate: () => openEditor(context))
            else if (today.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(s.nothingToday, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
              ),
            for (final h in today)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: HabitCard(habit: h, now: now),
              ),
            if (others.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(s.otherHabits, style: text.titleMedium?.copyWith(color: scheme.onSurfaceVariant)),
              const SizedBox(height: 10),
              for (final h in others)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: HabitCard(habit: h, now: now, compact: true),
                ),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        // Các tab nằm chung một IndexedStack: tắt hero để không trùng tag khi chuyển màn.
        heroTag: null,
        onPressed: () => openEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(s.newHabit),
      ),
    );
  }
}

/// Cấp độ, thanh XP, chuỗi dài nhất hiện tại và số lượt Đóng băng.
class _PlayerCard extends StatelessWidget {
  const _PlayerCard();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final stats = state.stats;
    final now = DateTime.now();
    final topStreak = state.habits.fold(0, (m, h) {
      final v = HabitEngine.visibleStreak(h, now, stats);
      return v > m ? v : m;
    });
    const onCard = Colors.white;

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2A2F4F), Color(0xFF3B2A4D)],
          ),
        ),
        child: Stack(
          children: [
            // Hai vòng sáng mờ trang trí, không dùng ảnh minh hoạ.
            Positioned(
              right: -40,
              top: -50,
              child: _Glow(size: 170, color: scheme.primary.withValues(alpha: 0.28)),
            ),
            const Positioned(
              right: 40,
              bottom: -60,
              child: _Glow(size: 120, color: Color(0x33F4A259)),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: [scheme.primary, const Color(0xFFF4A259)]),
                        ),
                        child: Text(
                          '${stats.level}',
                          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.level(stats.level),
                                style: text.titleMedium?.copyWith(color: onCard, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: stats.levelProgress,
                                minHeight: 8,
                                backgroundColor: onCard.withValues(alpha: 0.15),
                                color: scheme.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(s.xpProgress(stats.xpIntoLevel, stats.xpForNextLevel),
                                style: text.bodySmall?.copyWith(color: onCard.withValues(alpha: 0.7))),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _Stat(icon: '🔥', value: s.streakDays(topStreak), label: s.bestStreakLabel),
                      const SizedBox(width: 10),
                      _Stat(
                        icon: '❄️',
                        value: s.freezeCount(stats.freezes),
                        label: s.freezeLabel,
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (c) => AlertDialog(
                            title: Text('❄️ ${s.freezeLabel}'),
                            content: Text(s.freezeHelp),
                            actions: [FilledButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label, this.onTap});

  final String icon;
  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Material(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Text(icon, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                      Text(label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(color: Colors.white70)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Một thói quen: giờ, thời lượng + nghỉ, chuỗi, tỉ lệ 7 ngày, nút Check-in.
class HabitCard extends StatefulWidget {
  const HabitCard({super.key, required this.habit, required this.now, this.compact = false});

  final Habit habit;
  final DateTime now;

  /// Thói quen không có lịch hôm nay: không có nút Check-in.
  final bool compact;

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> {
  bool _busy = false;

  Future<void> _checkIn() async {
    final state = AppScope.read(context);
    final error = HabitEngine.validate(widget.habit, DateTime.now());
    if (error != null) return;
    setState(() => _busy = true);
    checkInHaptics();
    final CheckInResult result;
    try {
      result = await state.checkIn(widget.habit);
    } finally {
      // Tắt trạng thái bận ngay, không đợi người dùng đóng hộp thoại "Lên cấp".
      if (mounted) setState(() => _busy = false);
    }
    if (mounted) await showCheckInFeedback(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final h = widget.habit;
    final done = h.checkedInOn(widget.now);
    final streakState = HabitEngine.streakState(h, widget.now, state.stats);
    final streak = HabitEngine.visibleStreak(h, widget.now, state.stats);
    final rate = (state.completionRate(h, widget.now) * 100).round();

    final details = [
      if (h.reminderMinute != null)
        s.timeRange(fmtMinute(h.reminderMinute!), fmtMinute(h.endMinute!))
      else
        s.noReminder,
      s.duration(h.durationMinutes),
      if (h.restMinutes > 0) s.restAfter(h.restMinutes),
    ];
    final days = h.isDaily ? s.everyDay : [for (final d in h.weekdays.toList()..sort()) s.weekdayShort(d)].join(' ');

    return Card(
      clipBehavior: Clip.antiAlias,
      color: done ? scheme.tertiaryContainer.withValues(alpha: 0.6) : null,
      child: InkWell(
        onTap: () => HabitsDashboard.openEditor(context, h),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: done ? scheme.tertiary : scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(categoryIcon(h.category),
                    color: done ? scheme.onTertiary : scheme.onPrimaryContainer, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(h.name, style: text.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(
                      widget.compact ? '$days · ${details.first}' : details.join(' · '),
                      style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _Pill(
                          text: '🔥 ${s.streakDays(streak)}',
                          color: streak > 0 ? scheme.primary : scheme.outline,
                        ),
                        if (!widget.compact && streakState == StreakState.atRiskFreeze)
                          _Pill(text: '❄️ ${s.streakAtRisk}', color: const Color(0xFF3A86C8)),
                        if (!widget.compact && streakState == StreakState.broken)
                          _Pill(text: s.streakBroken, color: scheme.outline),
                        if (h.totalCheckIns > 0)
                          Text(s.completion7(rate),
                              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                      ],
                    ),
                  ],
                ),
              ),
              if (!widget.compact) ...[
                const SizedBox(width: 8),
                _CheckInButton(done: done, busy: _busy, onTap: done ? null : _checkIn),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
      );
}

class _CheckInButton extends StatelessWidget {
  const _CheckInButton({required this.done, required this.busy, required this.onTap});

  final bool done;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: done ? s.checkedIn : s.checkIn,
      child: Material(
        color: done ? scheme.tertiary : scheme.primary,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: busy ? null : onTap,
          child: SizedBox.square(
            dimension: 52,
            child: busy
                ? Padding(
                    padding: const EdgeInsets.all(15),
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: scheme.onPrimary),
                  )
                : Icon(done ? Icons.check_rounded : Icons.check_circle_outline_rounded,
                    color: done ? scheme.onTertiary : scheme.onPrimary, size: 28),
          ),
        ),
      ),
    );
  }
}

class _EmptyHabits extends StatelessWidget {
  const _EmptyHabits({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _HabitIconsBanner(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(s.noHabitsTitle, style: text.titleLarge),
                const SizedBox(height: 6),
                Text(s.noHabitsBody, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.45)),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onCreate,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(s.createHabit),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      );
}

/// Đầu thẻ "chưa có thói quen": các biểu tượng thói quen tiêu biểu thay cho ảnh phong cảnh.
class _HabitIconsBanner extends StatelessWidget {
  const _HabitIconsBanner();

  static const _items = [
    (Icons.self_improvement_rounded, Color(0xFF7C6CF2)),
    (Icons.directions_run_rounded, Color(0xFFFF7A45)),
    (Icons.menu_book_rounded, Color(0xFF2BA58F)),
    (Icons.water_drop_rounded, Color(0xFF3A8DFF)),
    (Icons.bedtime_rounded, Color(0xFFE9505E)),
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 120,
      color: scheme.surfaceContainerHigh,
      alignment: Alignment.center,
      child: Wrap(
        spacing: 12,
        children: [
          for (final (icon, color) in _items)
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: color, size: 26),
            ),
        ],
      ),
    );
  }
}
