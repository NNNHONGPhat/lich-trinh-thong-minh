import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../ui/place_photo.dart';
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
            for (final p in trips) Padding(padding: const EdgeInsets.only(bottom: 12), child: TripCard(plan: p)),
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
