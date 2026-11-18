import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../models/routine.dart';
import '../utils/format.dart';

/// Nhịp sinh hoạt: giờ dậy, giờ ngủ, giờ ăn. Dùng khi mở app lần đầu và khi chỉnh sửa.
class RoutineScreen extends StatefulWidget {
  const RoutineScreen({super.key, this.onboarding = false});

  final bool onboarding;

  @override
  State<RoutineScreen> createState() => _RoutineScreenState();
}

class _RoutineScreenState extends State<RoutineScreen> {
  late Routine _r;

  @override
  void initState() {
    super.initState();
    _r = AppScope.read(context).routine ?? const Routine();
  }

  Future<void> _pick(int minute, Routine Function(int) apply) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    );
    if (t != null) setState(() => _r = apply(t.hour * 60 + t.minute));
  }

  Future<void> _save() async {
    await AppScope.read(context).saveRoutine(_r);
    if (!widget.onboarding && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    Widget tile(IconData icon, String label, int value, Routine Function(int) apply) => ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: scheme.onPrimaryContainer, size: 20),
          ),
          title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: scheme.surfaceContainer, borderRadius: BorderRadius.circular(12)),
            child: Text(fmtMinute(value), style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          ),
          onTap: () => _pick(value, apply),
        );

    return Scaffold(
      appBar: AppBar(title: Text(widget.onboarding ? s.routineTitleOnboarding : s.routineTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
            child: Text(s.routineIntro, style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.45)),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                tile(Icons.wb_twilight_rounded, s.wake, _r.wakeMinute, (m) => _r.copyWith(wakeMinute: m)),
                const Divider(indent: 16, endIndent: 16),
                tile(Icons.free_breakfast_outlined, s.breakfast, _r.breakfastMinute,
                    (m) => _r.copyWith(breakfastMinute: m)),
                const Divider(indent: 16, endIndent: 16),
                tile(Icons.lunch_dining_outlined, s.lunch, _r.lunchMinute, (m) => _r.copyWith(lunchMinute: m)),
                const Divider(indent: 16, endIndent: 16),
                tile(Icons.dinner_dining_outlined, s.dinner, _r.dinnerMinute, (m) => _r.copyWith(dinnerMinute: m)),
                const Divider(indent: 16, endIndent: 16),
                tile(Icons.bedtime_outlined, s.sleep, _r.sleepMinute, (m) => _r.copyWith(sleepMinute: m)),
              ],
            ),
          ),
        ],
      ),
      // Nút Lưu cố định ở đáy, không che nội dung như nút nổi.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            label: Text(widget.onboarding ? s.getStarted : s.save),
          ),
        ),
      ),
    );
  }
}
