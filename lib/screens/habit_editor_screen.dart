import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/task_templates.dart';
import '../l10n/strings.dart';
import '../models/categories.dart';
import '../models/habit.dart';
import '../models/routine.dart';
import '../services/habit_engine.dart';
import '../ui/category_style.dart';
import '../utils/format.dart';

/// Tạo / sửa thói quen: tên, tần suất, giờ nhắc, thời gian làm và nghỉ.
class HabitEditorScreen extends StatefulWidget {
  const HabitEditorScreen({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorScreen> createState() => _HabitEditorScreenState();
}

class _HabitEditorScreenState extends State<HabitEditorScreen> {
  static const _durations = [5, 10, 15, 20, 30, 45, 60, 90, 120];
  static const _rests = [0, 5, 10, 15, 30];

  late final TextEditingController _name;
  final _nameFocus = FocusNode();
  late String _category;
  late Set<int> _days;
  int? _reminder;
  late int _duration;
  late int _rest;
  bool _reminderTouched = false;

  bool get _isNew => widget.habit == null;

  @override
  void initState() {
    super.initState();
    final h = widget.habit;
    _name = TextEditingController(text: h?.name ?? '');
    _category = h?.category ?? 'exercise';
    _days = {...(h?.weekdays ?? Habit.allWeekdays)};
    _reminder = h?.reminderMinute;
    _duration = h?.durationMinutes ?? 30;
    _rest = h?.restMinutes ?? 0;
    _reminderTouched = h != null;
  }

  @override
  void dispose() {
    _name.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  ({int minute, SuggestReason reason})? _suggestion(AppState state) => HabitTimeSuggester.suggest(
        category: _category,
        durationMinutes: _duration,
        restMinutes: _rest,
        weekdays: _days,
        routine: state.routine ?? const Routine(),
        habits: state.habits,
        checkIns: state.checkIns,
        excludeHabitId: widget.habit?.id,
      );

  void _applyTemplate(TaskTemplate t, bool vi) {
    setState(() {
      _name.text = t.title(vi);
      _name.selection = TextSelection.collapsed(offset: _name.text.length);
      _category = t.category;
      _duration = t.minutes;
      if (t.fixedMinute != null) {
        _reminder = t.fixedMinute;
        _reminderTouched = true;
      } else if (!_reminderTouched) {
        _reminder = null; // để gợi ý tự tính lại theo loại mới
      }
    });
    _nameFocus.unfocus();
  }

  Future<void> _pickTime(int initial) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
    );
    if (t != null) {
      setState(() {
        _reminder = t.hour * 60 + t.minute;
        _reminderTouched = true;
      });
    }
  }

  Future<void> _customMinutes(bool rest) async {
    final s = S.of(context);
    final controller = TextEditingController(text: '${rest ? _rest : _duration}');
    final v = await showDialog<int>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(rest ? s.restAfterLabel : s.howLong),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(suffixText: s.vi ? 'phút' : 'min'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(s.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(c, int.tryParse(controller.text.trim())),
            child: Text(s.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (v == null) return;
    setState(() => rest ? _rest = v.clamp(0, 240) : _duration = v.clamp(1, 600));
  }

  Future<void> _save() async {
    final s = S.of(context);
    final name = _name.text.trim();
    if (name.isEmpty) {
      _nameFocus.requestFocus();
      return;
    }
    if (_days.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.pickAtLeastOneDay)));
      return;
    }
    final state = AppScope.read(context);
    final reminder = _reminder ?? (_reminderTouched ? null : _suggestion(state)?.minute);
    final base = widget.habit ?? Habit(id: newId(), name: name, createdAt: DateTime.now());
    await state.saveHabit(base.copyWith(
      name: name,
      category: _category,
      weekdays: _days,
      reminderMinute: () => reminder,
      durationMinutes: _duration,
      restMinutes: _rest,
    ));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final s = S.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(s.deleteHabit),
        content: Text(s.deleteHabitQ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(s.delete)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await AppScope.read(context).deleteHabit(widget.habit!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final suggestion = _suggestion(state);
    // Thói quen mới chưa tự đặt giờ: dùng luôn giờ gợi ý.
    final shownReminder = _reminder ?? (_reminderTouched ? null : suggestion?.minute);
    final picks = taskTemplates.where((t) => t.category == _category).toList();

    Widget section(String title) => Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 10),
          child: Text(title, style: text.titleMedium),
        );

    Widget minuteChips(List<int> options, int value, bool rest) => Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final m in options)
              ChoiceChip(
                label: Text(m == 0 ? s.noRest : s.duration(m)),
                selected: value == m,
                onSelected: (_) => setState(() => rest ? _rest = m : _duration = m),
              ),
            ChoiceChip(
              label: Text(options.contains(value) ? s.custom : s.duration(value)),
              selected: !options.contains(value),
              onSelected: (_) => _customMinutes(rest),
            ),
          ],
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? s.newHabit : s.editHabit),
        actions: [
          if (!_isNew)
            IconButton(tooltip: s.deleteHabit, icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          RawAutocomplete<TaskTemplate>(
            textEditingController: _name,
            focusNode: _nameFocus,
            optionsBuilder: (v) => searchTemplates(v.text),
            displayStringForOption: (t) => t.title(s.vi),
            onSelected: (t) => _applyTemplate(t, s.vi),
            fieldViewBuilder: (context, controller, focusNode, onSubmit) => TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: _isNew,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: s.habitName,
                hintText: s.searchTaskHint,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
              onSubmitted: (_) => onSubmit(),
            ),
            optionsViewBuilder: (context, onSelected, options) => Align(
              alignment: Alignment.topLeft,
              child: Material(
                elevation: 6,
                color: scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: 280, maxWidth: MediaQuery.sizeOf(context).width - 32),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    shrinkWrap: true,
                    children: [
                      for (final t in options)
                        ListTile(
                          dense: true,
                          leading: Icon(categoryIcon(t.category), color: scheme.primary),
                          title: Text(t.title(s.vi), style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('${s.category(t.category)} · ${s.duration(t.minutes)}'),
                          onTap: () => onSelected(t),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          section(s.habitType),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final c in taskCategories)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      avatar: Icon(categoryIcon(c), size: 18),
                      label: Text(s.category(c)),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  ),
              ],
            ),
          ),
          if (picks.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in picks)
                  ActionChip(
                    label: Text(t.title(s.vi)),
                    backgroundColor: _name.text == t.title(s.vi) ? scheme.primaryContainer : null,
                    onPressed: () => _applyTemplate(t, s.vi),
                  ),
              ],
            ),
          ],
          section(s.frequency),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (label, days) in [
                (s.everyDay, Habit.allWeekdays),
                (s.weekdaysOnly, {1, 2, 3, 4, 5}),
                (s.weekendsOnly, {6, 7}),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: _days.length == days.length && _days.containsAll(days),
                  onSelected: (_) => setState(() => _days = {...days}),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var d = 1; d <= 7; d++)
                _DayToggle(
                  label: s.weekdayShort(d),
                  selected: _days.contains(d),
                  onTap: () => setState(() => _days.contains(d) ? _days.remove(d) : _days.add(d)),
                ),
            ],
          ),
          section(s.reminderTime),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.alarm_rounded, color: scheme.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          shownReminder == null ? s.noReminder : fmtMinute(shownReminder),
                          style: text.headlineSmall,
                        ),
                      ),
                      if (shownReminder != null)
                        IconButton(
                          tooltip: s.noReminder,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => setState(() {
                            _reminder = null;
                            _reminderTouched = true;
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(44)),
                    onPressed: () => _pickTime(shownReminder ?? suggestion?.minute ?? 7 * 60),
                    icon: const Icon(Icons.schedule_rounded, size: 18),
                    label: Text(s.pickTime),
                  ),
                  if (suggestion != null && suggestion.minute != shownReminder) ...[
                    const SizedBox(height: 10),
                    ActionChip(
                      avatar: Icon(Icons.auto_awesome, size: 16, color: scheme.primary),
                      label: Text(s.suggestedTime(fmtMinute(suggestion.minute))),
                      onPressed: () => setState(() {
                        _reminder = suggestion.minute;
                        _reminderTouched = true;
                      }),
                    ),
                  ],
                  if (suggestion != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      '${s.suggestedTime(fmtMinute(suggestion.minute))} – ${s.suggestReason(suggestion.reason.name)}',
                      style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
          ),
          section(s.howLong),
          minuteChips(_durations, _duration, false),
          section(s.restAfterLabel),
          minuteChips(_rests, _rest, true),
          if (shownReminder != null) ...[
            const SizedBox(height: 16),
            Text(
              [
                s.timeRange(fmtMinute(shownReminder), fmtMinute(shownReminder + _duration)),
                if (_rest > 0) s.restAfter(_rest),
              ].join(' · '),
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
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
            label: Text(s.save),
          ),
        ),
      ),
    );
  }
}

class _DayToggle extends StatelessWidget {
  const _DayToggle({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? scheme.secondary : Colors.transparent,
          border: Border.all(color: selected ? scheme.secondary : scheme.outline),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: selected ? scheme.onSecondary : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}
