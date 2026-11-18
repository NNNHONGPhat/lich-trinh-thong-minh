import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../models/categories.dart';
import '../models/trip_prefs.dart';
import '../ui/category_style.dart';
import '../utils/format.dart';
import 'plan_detail_screen.dart';

/// Tạo chuyến đi: điểm đến, ngày, và tuỳ chọn riêng cho chuyến
/// (sở thích, nhịp đi chơi, ngân sách nếu muốn tiết kiệm).
class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({super.key, this.initialCity, this.initialStart, this.initialDays});

  final String? initialCity;
  final DateTime? initialStart;
  final int? initialDays;

  @override
  State<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends State<CreateTripScreen> {
  String? _city;
  DateTime _start = dateOnly(DateTime.now().add(const Duration(days: 1)));
  int _days = 2;
  late TripPrefs _prefs;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final state = AppScope.read(context);
    if (state.cities.isNotEmpty) _city = state.cities.first;
    if (widget.initialCity != null && state.cities.contains(widget.initialCity)) _city = widget.initialCity;
    if (widget.initialStart != null) _start = dateOnly(widget.initialStart!);
    if (widget.initialDays != null) _days = widget.initialDays!.clamp(1, 5);
    _prefs = state.tripPrefs;
  }

  Future<void> _create() async {
    setState(() => _busy = true);
    final s = S.of(context);
    final plan = await AppScope.read(context).createTrip(
      title: s.tripTitle(_city!),
      city: _city!,
      startDate: _start,
      days: _days,
      prefs: _prefs,
      s: s,
    );
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => PlanDetailScreen(planId: plan.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final cities = AppScope.of(context).cities;

    Widget section(String title) => Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 8),
          child: Text(title, style: text.titleMedium),
        );

    return Scaffold(
      appBar: AppBar(title: Text(s.newTripTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          DropdownButtonFormField<String>(
            // Giãn theo màn hình: tên điểm đến dài không làm tràn khung.
            isExpanded: true,
            initialValue: _city,
            decoration: InputDecoration(labelText: s.destination, prefixIcon: const Icon(Icons.place_outlined)),
            items: [for (final c in cities) DropdownMenuItem(value: c, child: Text(c))],
            onChanged: (v) => setState(() => _city = v),
          ),
          if (_city != null && !(AppScope.of(context).placesByCity[_city] ?? const []).any((p) => p.isFood))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Expanded(child: Text(s.noFoodDataNote, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant))),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.event_outlined),
              title: Text(s.startDate),
              trailing: Text(fmtDate(_start), style: const TextStyle(fontWeight: FontWeight.w700)),
              onTap: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _start,
                  firstDate: dateOnly(DateTime.now()),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (d != null) setState(() => _start = d);
              },
            ),
          ),
          section(s.daysLabel(_days)),
          Slider(
            min: 1,
            max: 5,
            divisions: 4,
            value: _days.toDouble(),
            label: s.nDays(_days),
            onChanged: (v) => setState(() => _days = v.round()),
          ),
          section(s.sectionInterests),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in travelCategories)
                FilterChip(
                  avatar: Icon(categoryIcon(c), size: 18),
                  label: Text(s.category(c)),
                  selected: _prefs.interests.contains(c),
                  onSelected: (on) => setState(() {
                    final set = {..._prefs.interests};
                    on ? set.add(c) : set.remove(c);
                    _prefs = _prefs.copyWith(interests: set);
                  }),
                ),
            ],
          ),
          section(s.sectionPace),
          SegmentedButton<Pace>(
            showSelectedIcon: false,
            segments: [for (final p in Pace.values) ButtonSegment(value: p, label: Text(s.pace(p)))],
            selected: {_prefs.pace},
            onSelectionChanged: (v) => setState(() => _prefs = _prefs.copyWith(pace: v.first)),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(s.paceHint(_prefs.pace), style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(s.trackBudgetTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(s.trackBudgetSub),
            value: _prefs.trackBudget,
            onChanged: (v) => setState(() => _prefs = _prefs.copyWith(trackBudget: v)),
          ),
          if (_prefs.trackBudget) ...[
            Text(s.budgetLabel(fmtMoney(_prefs.dailyBudget)), style: text.titleSmall),
            Slider(
              min: 200000,
              max: 5000000,
              divisions: 48,
              value: _prefs.dailyBudget.toDouble().clamp(200000, 5000000),
              label: fmtMoney(_prefs.dailyBudget),
              onChanged: (v) => setState(() => _prefs = _prefs.copyWith(dailyBudget: v.round())),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _city == null || _busy || _prefs.interests.isEmpty ? null : _create,
            icon: _busy
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.auto_awesome),
            label: Text(s.suggestItinerary),
          ),
        ],
      ),
    );
  }
}
