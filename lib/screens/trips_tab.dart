import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../models/plan.dart';
import '../ui/place_photo.dart';
import '../ui/swipe_actions.dart';
import '../ui/travel_widgets.dart';
import 'create_trip_screen.dart';

/// Tab "Chuyến đi": các lịch trình đã tạo.
class TripsTab extends StatelessWidget {
  const TripsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final trips = AppScope.of(context).travelPlans;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    void create() => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateTripScreen()));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
          children: [
            Text(s.yourTrips, style: text.headlineMedium),
            const SizedBox(height: 16),
            if (trips.isEmpty)
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 160, child: PlacePhoto(id: 'ha-chua-cau')),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(s.tripsEmpty, style: TextStyle(color: scheme.onSurfaceVariant, height: 1.5)),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: create,
                            icon: const Icon(Icons.auto_awesome),
                            label: Text(s.suggestItinerary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            if (trips.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(s.swipeHint, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
              ),
            for (final p in trips)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SwipeActions(
                  itemKey: ValueKey(p.id),
                  name: p.title,
                  confirmText: s.deleteTripQ(p.title),
                  onDelete: () => AppScope.read(context).deletePlan(p.id),
                  onUndo: () => AppScope.read(context).restorePlan(p),
                  actions: [
                    ItemAction(icon: Icons.open_in_new_rounded, label: s.open, onTap: () => openPlan(context, p)),
                    ItemAction(
                      icon: Icons.edit_calendar_outlined,
                      label: s.editTripTitle,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => CreateTripScreen(editPlan: p)),
                      ),
                    ),
                    ItemAction(icon: Icons.edit_outlined, label: s.rename, onTap: () => _rename(context, p)),
                  ],
                  child: TripCard(plan: p),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: create,
        icon: const Icon(Icons.add),
        label: Text(s.newTrip),
      ),
    );
  }
}

Future<void> _rename(BuildContext context, Plan plan) async {
  final s = S.of(context);
  final controller = TextEditingController(text: plan.title);
  final name = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(s.rename),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (v) => Navigator.pop(c, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(s.cancel)),
        FilledButton(onPressed: () => Navigator.pop(c, controller.text), child: Text(s.save)),
      ],
    ),
  );
  final t = name?.trim() ?? '';
  if (t.isNotEmpty && t != plan.title && context.mounted) await AppScope.read(context).renamePlan(plan, t);
}
