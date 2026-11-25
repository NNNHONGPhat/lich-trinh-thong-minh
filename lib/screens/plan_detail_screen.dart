import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../data/photos.dart';
import '../models/place.dart';
import '../models/plan.dart';
import '../services/maps.dart';
import '../ui/category_style.dart';
import '../ui/place_photo.dart';
import '../ui/time_wheel_picker.dart';
import '../utils/format.dart';
import 'create_trip_screen.dart';

/// Xem lịch trình theo dòng thời gian và phản hồi từng mục để app học thói quen.
class PlanDetailScreen extends StatelessWidget {
  const PlanDetailScreen({super.key, required this.planId});

  final String planId;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = AppScope.of(context);
    final plan = state.planById(planId);
    if (plan == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(s.planDeleted)));
    }

    final actions = [
      if (plan.kind == PlanKind.travel)
        IconButton(
          tooltip: s.editTripTitle,
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => CreateTripScreen(editPlan: plan)),
          ),
        ),
      IconButton(
        tooltip: s.delete,
        icon: const Icon(Icons.delete_outline),
        onPressed: () async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: Text(s.deletePlanQ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s.cancel)),
                FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(s.delete)),
              ],
            ),
          );
          if (ok == true && context.mounted) {
            Navigator.pop(context);
            await state.deletePlan(plan.id);
          }
        },
      ),
    ];

    if (plan.days <= 1) {
      return Scaffold(
        appBar: AppBar(title: Text(plan.title), actions: actions),
        body: _DayTimeline(plan: plan, day: 0),
      );
    }
    return DefaultTabController(
      length: plan.days,
      child: Scaffold(
        appBar: AppBar(
          title: Text(plan.title),
          actions: actions,
          bottom: TabBar(
            isScrollable: plan.days > 3,
            tabs: [
              for (var d = 0; d < plan.days; d++)
                Tab(text: s.dayTab(d + 1, fmtDate(plan.startDate.add(Duration(days: d))).substring(0, 5))),
            ],
          ),
        ),
        body: TabBarView(
          children: [for (var d = 0; d < plan.days; d++) _DayTimeline(plan: plan, day: d)],
        ),
      ),
    );
  }
}

Future<void> _openMaps(BuildContext context, Uri uri) async {
  final s = S.of(context);
  final messenger = ScaffoldMessenger.of(context);
  var ok = false;
  try {
    ok = await GoogleMaps.open(uri);
  } catch (_) {}
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(s.mapsOpenFailed)));
}

class _DayTimeline extends StatelessWidget {
  const _DayTimeline({required this.plan, required this.day});

  final Plan plan;
  final int day;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final items = plan.itemsForDay(day);
    final cost = items.fold(0, (sum, i) => sum + i.cost);
    final stops = [for (final i in items) if (i.mapsQuery != null) i.mapsQuery!];
    final allVerified = items.where((i) => i.cost > 0).every((i) => i.priceVerified);
    final trackBudget = plan.budget != null;
    final unknown = items.where((i) => i.kind == ItemKind.activity && !i.costKnown).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        if (plan.unscheduled.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.notEnoughTime, style: text.titleSmall?.copyWith(color: scheme.onErrorContainer)),
                const SizedBox(height: 4),
                Text(plan.unscheduled.join('\n'), style: TextStyle(color: scheme.onErrorContainer)),
              ],
            ),
          ),
        if (plan.kind == PlanKind.travel) ...[
          _AdjustBar(plan: plan, day: day),
          const SizedBox(height: 12),
          if (trackBudget) ...[
            _DayBudget(
              budget: plan.budgetPerDay!,
              known: cost,
              approx: !allVerified,
              unknown: unknown,
            ),
            const SizedBox(height: 12),
          ],
          if (stops.isNotEmpty) ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.secondary,
                foregroundColor: scheme.onSecondary,
              ),
              onPressed: () => _openMaps(context, GoogleMaps.route(stops)),
              icon: const Icon(Icons.route_rounded, size: 20),
              label: Text(s.dayRoute),
            ),
          ],
          if (!allVerified || stops.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 14, bottom: 4),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 18, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(s.unverifiedNotice,
                        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant, height: 1.45)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
        ],
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Text(s.noActivities, textAlign: TextAlign.center),
          ),
        for (var i = 0; i < items.length; i++)
          _ItemTile(plan: plan, item: items[i], isLast: i == items.length - 1),
        const SizedBox(height: 12),
        Text(s.feedbackTip,
            style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant), textAlign: TextAlign.center),
      ],
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.plan, required this.item, required this.isLast});

  final Plan plan;
  final PlanItem item;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final state = AppScope.read(context);
    final postponed = item.status == ItemStatus.postponed;
    final skipped = item.status == ItemStatus.skipped || postponed;
    final done = item.status == ItemStatus.done;
    final isMeal = item.kind == ItemKind.meal;
    final dotColor = done
        ? scheme.tertiary
        : isMeal
            ? scheme.outline
            : scheme.primary;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 50,
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fmtMinute(item.startMinute), style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                  Text(fmtMinute(item.endMinute), style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          ),
          SizedBox(
            width: 24,
            child: Column(
              children: [
                const SizedBox(height: 18),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: done ? dotColor : scheme.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: dotColor, width: 3),
                  ),
                ),
                if (!isLast) Expanded(child: Container(width: 2, color: scheme.outlineVariant)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 4, 10),
                decoration: BoxDecoration(
                  color: isMeal ? scheme.surfaceContainerLow : scheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: scheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.refId != null && photoFor(item.refId!) != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 10, bottom: 10),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: AspectRatio(
                            aspectRatio: 16 / 7,
                            child: PlacePhoto(id: item.refId!, category: item.category),
                          ),
                        ),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            done ? Icons.check_circle_rounded : categoryIcon(item.category),
                            size: 18,
                            color: done ? scheme.tertiary : scheme.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.title,
                            style: text.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              decoration: skipped ? TextDecoration.lineThrough : null,
                              color: skipped ? scheme.outline : null,
                            ),
                          ),
                        ),
                        _StatusMenu(plan: plan, item: item, state: state),
                      ],
                    ),
                    if (item.note.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4, right: 10),
                        child: Text(item.note, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                      ),
                    if (postponed)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('↪ ${s.postponedLabel}',
                            style: text.bodySmall?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700)),
                      ),
                    if (item.rating != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('★' * item.rating! + '☆' * (5 - item.rating!),
                            style: const TextStyle(color: Color(0xFFF4A259))),
                      ),
                    if (item.mapsQuery != null) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (plan.budget != null) _PriceTag(item: item),
                          _MapsButton(
                            icon: Icons.directions_rounded,
                            label: s.directions,
                            filled: true,
                            onTap: () => _openMaps(context, GoogleMaps.directionsTo(item.mapsQuery!)),
                          ),
                          _MapsButton(
                            icon: Icons.place_outlined,
                            label: s.viewOnMaps,
                            onTap: () => _openMaps(context, GoogleMaps.search(item.mapsQuery!)),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceTag extends StatelessWidget {
  const _PriceTag({required this.item});

  final PlanItem item;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    if (!item.costKnown) return const SizedBox.shrink();
    final price = item.cost == 0 ? s.free : fmtMoney(item.cost);
    final label = item.priceVerified ? price : '~$price · ${s.estimated}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: scheme.onSurfaceVariant)),
    );
  }
}

class _MapsButton extends StatelessWidget {
  const _MapsButton({required this.icon, required this.label, required this.onTap, this.filled = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = filled ? scheme.onPrimary : scheme.primary;
    return Material(
      color: filled ? scheme.primary : scheme.primaryContainer.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 4),
              Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusMenu extends StatelessWidget {
  const _StatusMenu({required this.plan, required this.item, required this.state});

  final Plan plan;
  final PlanItem item;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SizedBox(
      width: 36,
      height: 28,
      child: PopupMenuButton<String>(
        padding: EdgeInsets.zero,
        iconSize: 20,
        onSelected: (v) async {
          switch (v) {
            case 'done':
              await state.setItemStatus(plan, item, ItemStatus.done);
            case 'skip':
              await state.setItemStatus(plan, item, ItemStatus.skipped);
            case 'reset':
              await state.setItemStatus(plan, item, ItemStatus.planned);
            case 'time':
              if (!context.mounted) return;
              final t = await showTimeWheel(context, initialMinute: item.startMinute, title: s.changeTime);
              if (t != null) await state.moveItem(plan, item, t);
            case 'swap':
              if (!context.mounted) return;
              final p = await pickPlace(context, plan: plan, item: item);
              if (p != null) await state.swapItem(plan, item, p);
            case 'remove':
              await state.removeItem(plan, item);
            case 'rate':
              if (!context.mounted) return;
              final r = await _askRating(context, s, item.rating ?? 4);
              if (r != null) await state.rateItem(plan, item, r);
          }
        },
        itemBuilder: (_) => [
          if (item.isLearnable) ...[
            PopupMenuItem(value: 'done', child: Text(s.markDone)),
            PopupMenuItem(value: 'skip', child: Text(s.markSkip)),
            PopupMenuItem(value: 'rate', child: Text(s.rate)),
            if (item.status != ItemStatus.planned) PopupMenuItem(value: 'reset', child: Text(s.resetStatus)),
            const PopupMenuDivider(),
          ],
          PopupMenuItem(value: 'time', child: Text(s.changeTime)),
          if (plan.kind == PlanKind.travel) PopupMenuItem(value: 'swap', child: Text(s.swapPlace)),
          PopupMenuItem(value: 'remove', child: Text(s.removeFromPlan)),
        ],
      ),
    );
  }

  Future<int?> _askRating(BuildContext context, S s, int initial) {
    var value = initial;
    return showDialog<int>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(item.title),
          content: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  icon: Icon(i <= value ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: const Color(0xFFF4A259), size: 32),
                  onPressed: () => setState(() => value = i),
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: Text(s.cancel)),
            FilledButton(onPressed: () => Navigator.pop(c, value), child: Text(s.save)),
          ],
        ),
      ),
    );
  }
}

/// Ngân sách của một ngày (tổng ngân sách chia đều theo số ngày) và phần giá đã biết.
/// Quán / chợ chưa có giá thì ghi rõ số điểm chưa rõ giá thay vì cộng thành 0 đ.
class _DayBudget extends StatelessWidget {
  const _DayBudget({required this.budget, required this.known, required this.approx, required this.unknown});

  final int budget;
  final int known;
  final bool approx;
  final int unknown;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final over = known > budget;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: scheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.dayBudgetLabel, style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
          Text(fmtMoney(budget), style: text.headlineSmall),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: budget <= 0 ? 0 : (known / budget).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: scheme.surfaceContainerHighest,
              color: over ? scheme.error : scheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            s.knownCost('${approx ? '~' : ''}${fmtMoney(known)}'),
            style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: over ? scheme.error : null),
          ),
          if (unknown > 0)
            Text(s.unknownPriceCount(unknown), style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

/// Phút bắt đầu áp dụng điều chỉnh: nếu ngày này là hôm nay thì từ bây giờ, không thì cả ngày.
int _fromMinute(Plan plan, int day) {
  final date = dateOnly(plan.startDate).add(Duration(days: day));
  final now = DateTime.now();
  return date == dateOnly(now) ? now.hour * 60 + now.minute : 0;
}

/// Hàng nút "Điều chỉnh theo thực tế": trễ giờ (kẹt xe…), trời mưa, thêm điểm.
class _AdjustBar extends StatelessWidget {
  const _AdjustBar({required this.plan, required this.day});

  final Plan plan;
  final int day;

  Future<void> _late(BuildContext context) async {
    final s = S.of(context);
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final minutes = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(s.lateHowMuch, style: Theme.of(c).textTheme.titleMedium),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in const [15, 30, 45, 60, 90, 120])
                    ActionChip(label: Text('+${s.minutesLabel(m)}'), onPressed: () => Navigator.pop(c, m)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (minutes == null) return;
    final overflow = await state.shiftDay(plan, day, _fromMinute(plan, day), minutes);
    messenger.showSnackBar(SnackBar(
      content: Text(overflow > 0 ? '${s.shifted(minutes)} ${s.overflowWarn(overflow)}' : s.shifted(minutes)),
    ));
  }

  Future<void> _rain(BuildContext context) async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final n = await AppScope.read(context).rainSwap(plan, day, fromMinute: _fromMinute(plan, day), note: s.rainNote);
    messenger.showSnackBar(SnackBar(content: Text(n > 0 ? s.rainSwapped(n) : s.rainNothing)));
  }

  Future<void> _add(BuildContext context) async {
    final s = S.of(context);
    final state = AppScope.read(context);
    final items = plan.itemsForDay(day);
    final suggested = items.isEmpty ? 9 * 60 : items.last.endMinute + 15;
    final at = await showTimeWheel(context, initialMinute: suggested.clamp(0, 23 * 60), title: s.pickStopTime);
    if (at == null || !context.mounted) return;
    final place = await pickPlace(context, plan: plan, atMinute: at);
    if (place != null) await state.addItem(plan, day, place, at);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(s.adjustTitle, style: text.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(avatar: const Icon(Icons.traffic_rounded, size: 18), label: Text(s.runningLate), onPressed: () => _late(context)),
            ActionChip(avatar: const Icon(Icons.umbrella_rounded, size: 18), label: Text(s.rainyDay), onPressed: () => _rain(context)),
            ActionChip(avatar: const Icon(Icons.add_location_alt_outlined, size: 18), label: Text(s.addStop), onPressed: () => _add(context)),
          ],
        ),
      ],
    );
  }
}

/// Chọn một địa điểm thay thế / thêm mới: gợi ý gần, đang mở cửa; có nút "Chỉ nơi trong nhà".
Future<Place?> pickPlace(BuildContext context, {required Plan plan, PlanItem? item, int? atMinute}) {
  final s = S.of(context);
  final state = AppScope.read(context);
  var indoor = false;
  return showModalBottomSheet<Place>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (c) => StatefulBuilder(
      builder: (c, setState) {
        final options = state.alternativesFor(plan, item: item, atMinute: atMinute, indoorOnly: indoor);
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(c).height * 0.7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 12, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(item == null ? s.addStop : s.swapPlace, style: Theme.of(c).textTheme.titleMedium),
                      ),
                      FilterChip(
                        avatar: const Icon(Icons.umbrella_rounded, size: 18),
                        label: Text(s.indoorOnly),
                        selected: indoor,
                        onSelected: (v) => setState(() => indoor = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: options.isEmpty
                      ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(s.noAlternatives)))
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                          itemCount: options.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 6),
                          itemBuilder: (_, i) {
                            final p = options[i];
                            return ListTile(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SizedBox(width: 52, height: 52, child: PlacePhoto(id: p.id, category: p.category)),
                              ),
                              title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                              subtitle: Text(
                                '${s.category(p.category)} · ${fmtMinute(p.openMinute)}–${fmtMinute(p.closeMinute % (24 * 60))}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Icon(categoryIcon(p.category)),
                              onTap: () => Navigator.pop(c, p),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}
