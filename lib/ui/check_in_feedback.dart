import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../services/habit_engine.dart';

/// Rung + âm thanh ngay khi bấm Check-in (bước "Phát hiệu ứng âm thanh / Rung").
/// Không chờ kết quả: nền tảng không hỗ trợ (vd. một số trình duyệt) cũng không
/// được làm chậm hay chặn việc check-in.
void checkInHaptics() {
  unawaited(HapticFeedback.mediumImpact().catchError((_) {}));
  unawaited(SystemSound.play(SystemSoundType.click).catchError((_) {}));
}

/// Hiện kết quả check-in: +XP, chuỗi ngày, Freeze; và chúc mừng nếu lên cấp.
Future<void> showCheckInFeedback(BuildContext context, CheckInResult r) async {
  final s = S.of(context);
  final scheme = Theme.of(context).colorScheme;
  final lines = [
    if (r.usedFreeze) s.usedFreezeMsg,
    if (r.streakReset) s.streakResetMsg,
    if (r.earnedFreeze) s.earnedFreezeMsg,
  ];
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.secondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(10)),
              child: Text(s.xpGained(r.xpGained),
                  style: TextStyle(color: scheme.onPrimary, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${r.habit.name} · ${s.streakNow(r.habit.currentStreak)}',
                    style: TextStyle(color: scheme.onSecondary, fontWeight: FontWeight.w700),
                  ),
                  for (final l in lines)
                    Text(l, style: TextStyle(color: scheme.onSecondary.withValues(alpha: 0.8), fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );

  if (r.leveledUp && context.mounted) {
    await showDialog<void>(
      context: context,
      builder: (c) => _LevelUpDialog(level: r.stats.level),
    );
  }
}

class _LevelUpDialog extends StatelessWidget {
  const _LevelUpDialog({required this.level});

  final int level;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.4, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Container(
                width: 96,
                height: 96,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: [scheme.primary, const Color(0xFFF4A259)]),
                ),
                child: Text(
                  '$level',
                  style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(s.levelUpTitle, style: text.headlineSmall),
            const SizedBox(height: 8),
            Text(s.levelUpBody(level), textAlign: TextAlign.center, style: text.bodyMedium),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: () => Navigator.pop(context),
              child: Text(s.awesome),
            ),
          ],
        ),
      ),
    );
  }
}
