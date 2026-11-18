import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../ui/place_photo.dart';
import '../ui/travel_widgets.dart';
import 'place_list_screen.dart';

/// Tất cả điểm đến trên cả nước, lọc theo Miền Bắc / Trung / Nam.
class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key, this.initialRegion});

  /// north | central | south; null = tất cả.
  final String? initialRegion;

  @override
  State<DestinationsScreen> createState() => _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  late String? _region = widget.initialRegion;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = AppScope.of(context);
    final cities = _region == null ? state.cities : state.citiesIn(_region!);

    return Scaffold(
      appBar: AppBar(title: Text(s.destinationsTitle)),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 52,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                scrollDirection: Axis.horizontal,
                children: [
                  for (final r in [null, 'north', 'central', 'south'])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(r == null ? s.allCategories : s.region(r)),
                        selected: _region == r,
                        onSelected: (_) => setState(() => _region = r),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 260,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.82,
              ),
              itemCount: cities.length,
              itemBuilder: (context, i) {
                final city = cities[i];
                final count = state.placesByCity[city]?.length ?? 0;
                return Material(
                  clipBehavior: Clip.antiAlias,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlaceListScreen(title: s.exploreCity(city), filter: (p) => p.city == city),
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        PlacePhoto(id: cityPhotoId(city, state), overlay: true),
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 12,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(city,
                                  maxLines: 2,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800, height: 1.15)),
                              const SizedBox(height: 2),
                              Text('${s.region(state.regionByCity[city] ?? 'central')} · ${s.placesCount(count)}',
                                  maxLines: 2,
                                  style: const TextStyle(color: Colors.white70, fontSize: 11)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
