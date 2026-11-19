import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../data/photos.dart';
import '../models/place.dart';
import '../services/maps.dart';
import '../ui/category_style.dart';
import '../ui/place_photo.dart';
import '../ui/travel_widgets.dart';
import '../utils/format.dart';
import 'create_trip_screen.dart';

/// Trang giới thiệu một địa điểm: ảnh lớn, thông tin, chỉ đường.
class PlaceDetailScreen extends StatelessWidget {
  const PlaceDetailScreen({super.key, required this.place});

  final Place place;

  Future<void> _open(BuildContext context, Uri uri) async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    var ok = false;
    try {
      ok = await GoogleMaps.open(uri);
    } catch (_) {}
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(s.mapsOpenFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final p = place;
    final description = p.description.isNotEmpty ? p.description : s.category(p.category);

    Widget info(IconData icon, String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, size: 20, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
                    Text(value, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
          ),
        );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            stretch: true,
            backgroundColor: scheme.surface,
            foregroundColor: Colors.white,
            actions: [
              Padding(padding: const EdgeInsets.only(right: 12), child: FavoriteButton(placeId: p.id)),
            ],
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.black38,
                child: BackButton(color: Colors.white, onPressed: () => Navigator.maybePop(context)),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  PlacePhoto(id: p.id, category: p.category, overlay: true),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 18,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(8)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(categoryIcon(p.category), size: 14, color: scheme.onPrimary),
                              const SizedBox(width: 4),
                              Text(s.category(p.category),
                                  style: TextStyle(
                                      color: scheme.onPrimary, fontSize: 12, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          p.name,
                          style: text.headlineMedium?.copyWith(
                            color: Colors.white,
                            shadows: const [Shadow(blurRadius: 12, color: Colors.black54)],
                          ),
                        ),
                        Text(p.rating == null ? p.city : '${p.city}  ·  ★ ${p.rating!.toStringAsFixed(1)} (${s.ratingNote})',
                            style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _open(context, GoogleMaps.directionsTo(p.mapsQuery)),
                          icon: const Icon(Icons.directions_rounded),
                          label: Text(s.directions),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _open(context, GoogleMaps.search(p.mapsQuery)),
                          icon: const Icon(Icons.map_outlined),
                          label: Text(s.viewOnMaps),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(s.aboutPlace, style: text.titleLarge),
                  const SizedBox(height: 6),
                  Text(description, style: text.bodyLarge?.copyWith(height: 1.5)),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: Column(
                        children: [
                          info(Icons.payments_outlined, s.priceLabel,
                              !p.costKnown
                                  ? '${s.noInfoYet} · ${s.checkOnMapsShort}'
                                  : p.cost == 0
                                      ? s.free
                                      : p.priceEstimated
                                          ? '${groupThousands(p.priceMin!)}–${fmtMoney(p.priceMax!)} ${s.perPerson} · ${s.estimatedByType}'
                                          : '~${fmtMoney(p.cost)} · ${s.estimated}'),
                          info(Icons.schedule_rounded, s.openingHoursLabel,
                              p.openingHoursText != null
                                  ? '${p.openingHoursText} · ${s.fromOsmNote}'
                                  : !p.hoursKnown
                                      ? '${s.noInfoYet} · ${s.checkOnMapsShort}'
                                      : '${hoursRange(s, p, sep: ' – ')} · ${s.estimated}'),
                          info(Icons.hourglass_bottom_rounded, s.visitTime(s.duration(p.durationMinutes)),
                              s.duration(p.durationMinutes)),
                          info(Icons.place_outlined, s.addressLabel, p.address ?? '${p.name}, ${p.city}'),
                          if (p.cuisine != null) info(Icons.restaurant_menu_rounded, s.cuisineLabel, s.cuisine(p.cuisine!)),
                          if (p.phone != null)
                            InkWell(
                              onTap: () => _open(context, Uri(scheme: 'tel', path: p.phone!.replaceAll(RegExp(r'[^0-9+]'), ''))),
                              child: info(Icons.call_outlined, s.phoneLabel, p.phone!),
                            ),
                          if (p.website != null)
                            InkWell(
                              onTap: () => _open(context, Uri.parse(p.website!.startsWith('http') ? p.website! : 'https://${p.website}')),
                              child: info(Icons.public_rounded, s.websiteLabel, p.website!),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(s.estimatedInfoNote, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 6),
                  if (photoFor(p.id)?.illustrative ?? false)
                    Text(s.illustrativePhoto, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  PhotoCreditLine(id: p.id),
                  if (p.fromOsm && p.source != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        onPressed: () => _open(context, Uri.parse(p.source!)),
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: Text('${s.osmSource} · ${s.osmAttribution}', style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  if (p.wikidata != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        style: TextButton.styleFrom(padding: EdgeInsets.zero),
                        onPressed: () => _open(context, Uri.parse(p.wikidata!)),
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        label: Text(s.dataFromWikidata, style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  const SizedBox(height: 22),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => CreateTripScreen(initialCity: p.city)),
                    ),
                    icon: const Icon(Icons.auto_awesome),
                    label: Text(s.planTripIn(p.city)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
