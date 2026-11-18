import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../services/reminders.dart';
import '../settings.dart';
import '../ui/category_style.dart';
import '../ui/check_in_feedback.dart';
import '../utils/format.dart';

/// Thanh nhắc nổi trên đầu màn hình khi một thói quen / điểm đến sắp tới giờ.
/// Chạy trên mọi nền tảng (kể cả web), bổ sung cho thông báo hệ thống.
class ReminderBanner extends StatefulWidget {
  const ReminderBanner({super.key});

  @override
  State<ReminderBanner> createState() => _ReminderBannerState();
}

class _ReminderBannerState extends State<ReminderBanner> {
  Timer? _ticker;

  /// Các lần nhắc đã đóng (x) trong phiên này.
  final _closed = <String>{};

  /// Các lần nhắc được hoãn: key -> thời điểm nhắc lại.
  final _snoozed = <String, DateTime>{};

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Set<String> get _hidden {
    final now = DateTime.now();
    _snoozed.removeWhere((_, until) => !now.isBefore(until));
    return {..._closed, ..._snoozed.keys};
  }

  Future<void> _act(ReminderService service, ReminderEntry e, String action) async {
    if (action == ReminderService.actionCheckIn) checkInHaptics();
    final result = await service.handleAction(e, action);
    if (result != null && mounted) await showCheckInFeedback(context, result);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    AppScope.of(context); // rebuild khi dữ liệu thay đổi
    SettingsScope.of(context);
    final service = ReminderScope.of(context);
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final e = service.due(DateTime.now(), hidden: _hidden);

    final actions = e == null
        ? const <Widget>[]
        : e.isHabit
            ? [
                _Action(label: s.checkIn, filled: true, onTap: () => _act(service, e, ReminderService.actionCheckIn)),
                _Action(label: s.skipToday, onTap: () => _act(service, e, ReminderService.actionSkip)),
                _Action(
                  label: s.snooze10,
                  onTap: () => setState(() => _snoozed[e.key] = DateTime.now().add(const Duration(minutes: 10))),
                ),
              ]
            : [
                _Action(label: s.markDone, filled: true, onTap: () => _act(service, e, ReminderService.actionDone)),
                _Action(label: s.markSkip, onTap: () => _act(service, e, ReminderService.actionSkip)),
                _Action(
                  label: s.snooze10,
                  onTap: () => setState(() => _snoozed[e.key] = DateTime.now().add(const Duration(minutes: 10))),
                ),
              ];

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      transitionBuilder: (child, anim) => SizeTransition(sizeFactor: anim, child: child),
      child: e == null
          ? const SizedBox.shrink()
          : SafeArea(
              key: ValueKey(e.key),
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Material(
                  color: scheme.secondary,
                  elevation: 6,
                  shadowColor: Colors.black38,
                  borderRadius: BorderRadius.circular(22),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(12)),
                              child: Icon(categoryIcon(e.category), color: scheme.onPrimary, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _label(s, e),
                                    style: text.labelMedium?.copyWith(
                                      color: scheme.onSecondary.withValues(alpha: 0.75),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${fmtMinute(e.start.hour * 60 + e.start.minute)} · ${e.title}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.titleMedium?.copyWith(
                                      color: scheme.onSecondary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                              color: scheme.onSecondary,
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => setState(() => _closed.add(e.key)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(spacing: 6, runSpacing: 6, children: actions),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  String _label(S s, ReminderEntry e) {
    final mins = e.start.difference(DateTime.now()).inMinutes;
    final head = mins > 0 ? '${s.upNext} · ${s.startsIn(mins)}' : s.itsTime;
    final h = e.habit;
    if (h == null) return head;
    return [head, s.duration(h.durationMinutes), if (h.restMinutes > 0) s.restAfter(h.restMinutes)].join(' · ');
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.label, required this.onTap, this.filled = false});

  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: filled ? scheme.primary : scheme.onSecondary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: filled ? scheme.onPrimary : scheme.onSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
