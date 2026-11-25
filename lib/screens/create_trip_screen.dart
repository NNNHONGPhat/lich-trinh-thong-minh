import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../models/categories.dart';
import '../models/plan.dart';
import '../models/trip_prefs.dart';
import '../ui/category_style.dart';
import '../utils/format.dart';
import 'plan_detail_screen.dart';

/// Tạo chuyến đi: điểm đến, ngày, và tuỳ chọn riêng cho chuyến
/// (sở thích, nhịp đi chơi, ngân sách nếu muốn tiết kiệm).
class CreateTripScreen extends StatefulWidget {
  const CreateTripScreen({super.key, this.initialCity, this.initialStart, this.initialDays, this.editPlan});

  /// Sửa chuyến đã có: điền sẵn điểm đến, ngày, ngân sách; lưu thì gợi ý lại và thay chuyến cũ.
  final Plan? editPlan;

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
  late final TextEditingController _daysCtl;
  late final TextEditingController _budgetCtl;

  static const maxDays = 30;

  @override
  void initState() {
    super.initState();
    final state = AppScope.read(context);
    if (state.cities.isNotEmpty) _city = state.cities.first;
    if (widget.initialCity != null && state.cities.contains(widget.initialCity)) _city = widget.initialCity;
    if (widget.initialStart != null) _start = dateOnly(widget.initialStart!);
    _prefs = state.tripPrefs;
    _days = (widget.initialDays ?? _prefs.days).clamp(1, maxDays);
    final edit = widget.editPlan;
    if (edit != null) {
      if (edit.city != null && state.cities.contains(edit.city)) _city = edit.city;
      _start = dateOnly(edit.startDate);
      _days = edit.days.clamp(1, maxDays);
      _prefs = _prefs.copyWith(trackBudget: edit.budget != null, totalBudget: edit.budget ?? _prefs.totalBudget, days: _days);
    }
    _daysCtl = TextEditingController(text: '$_days');
    _budgetCtl = TextEditingController(text: groupThousands(_prefs.totalBudget));
  }

  @override
  void dispose() {
    _daysCtl.dispose();
    _budgetCtl.dispose();
    super.dispose();
  }

  void _setDays(int d) {
    final v = d.clamp(1, maxDays);
    setState(() => _days = v);
    if (_daysCtl.text != '$v') _daysCtl.text = '$v';
  }

  Future<void> _create() async {
    setState(() => _busy = true);
    final s = S.of(context);
    final edit = widget.editPlan;
    // Giữ tên người dùng đã đặt; tên mặc định ("Khám phá X") thì đổi theo điểm đến mới.
    final plan = await AppScope.read(context).createTrip(
      replacing: edit,
      title: edit != null && edit.title != s.tripTitle(edit.city ?? '') ? edit.title : s.tripTitle(_city!),
      city: _city!,
      startDate: _start,
      days: _days,
      prefs: _prefs,
      s: s,
    );
    if (!mounted) return;
    // Đang sửa (mở từ màn chuyến đi): quay lại màn đó, nó tự cập nhật theo lịch mới.
    if (edit != null) {
      Navigator.pop(context);
      return;
    }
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
      appBar: AppBar(title: Text(widget.editPlan == null ? s.newTripTitle : s.editTripTitle)),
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
                  firstDate: _start.isBefore(dateOnly(DateTime.now())) ? _start : dateOnly(DateTime.now()),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (d != null) setState(() => _start = d);
              },
            ),
          ),
          section(s.tripDaysLabel),
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: _days > 1 ? () => _setDays(_days - 1) : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _daysCtl,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
                  decoration: InputDecoration(suffixText: s.nDays(_days).replaceAll(RegExp(r'^\d+\s*'), '')),
                  style: text.titleLarge,
                  onChanged: (v) {
                    final n = int.tryParse(v);
                    if (n != null && n >= 1) setState(() => _days = n.clamp(1, maxDays));
                  },
                  onEditingComplete: () => _setDays(_days),
                ),
              ),
              const SizedBox(width: 12),
              IconButton.filledTonal(
                onPressed: _days < maxDays ? () => _setDays(_days + 1) : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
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
            const SizedBox(height: 4),
            TextField(
              controller: _budgetCtl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, const ThousandsFormatter()],
              decoration: InputDecoration(
                labelText: s.totalBudgetLabel,
                prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                suffixText: 'đ',
              ),
              onChanged: (v) => setState(
                () => _prefs = _prefs.copyWith(totalBudget: int.tryParse(v.replaceAll('.', '')) ?? 0),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                s.perDayBudget(fmtMoney(_prefs.copyWith(days: _days).dailyBudget)),
                style: text.bodyMedium?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
              ),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _city == null || _busy || _prefs.interests.isEmpty ? null : _create,
            icon: _busy
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.auto_awesome),
            label: Text(widget.editPlan == null ? s.suggestItinerary : s.updateItinerary),
          ),
        ],
      ),
    );
  }
}

/// Tự chèn dấu chấm hàng nghìn khi gõ số tiền ("3000000" -> "3.000.000").
class ThousandsFormatter extends TextInputFormatter {
  const ThousandsFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll('.', '');
    if (digits.isEmpty) return newValue.copyWith(text: '');
    final n = int.tryParse(digits.length > 12 ? digits.substring(0, 12) : digits) ?? 0;
    final text = groupThousands(n);
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
