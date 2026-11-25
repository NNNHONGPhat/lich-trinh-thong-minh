import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/photos.dart';
import '../l10n/strings.dart';
import '../models/place.dart';
import '../models/plan.dart';
import '../screens/place_detail_screen.dart';
import '../screens/plan_detail_screen.dart';
import '../utils/format.dart';
import 'category_style.dart';
import 'place_photo.dart';

/// Ảnh đại diện của từng thành phố: ảnh riêng nếu có (Đà Lạt, Hội An), không thì
/// ảnh của địa danh nổi tiếng nhất ở đó.
String cityPhotoId(String city, [AppState? state]) {
  final own = switch (city) {
    'Đà Lạt' => 'city-dalat',
    'Hội An' => 'city-hoian',
    'Vinh' => 'city-vinh',
    'Hà Tiên' => 'city-hatien',
    'Pleiku' => 'city-pleiku',
    'Mộc Châu' => 'city-mocchau',
    'Kon Tum' => 'city-kontum',
    _ => null,
  };
  if (own != null) return own;
  final places = [
    for (final p in state?.placesByCity[city] ?? const <Place>[])
      if (photoFor(p.id) != null) p,
  ]..sort((a, b) => b.rank.compareTo(a.rank));
  return places.isEmpty ? 'city-none' : places.first.id;
}

void openPlace(BuildContext context, Place p) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => PlaceDetailScreen(place: p)));

void openPlan(BuildContext context, Plan p) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => PlanDetailScreen(planId: p.id)));

String priceText(S s, Place p) => !p.costKnown
    ? ''
    : p.cost == 0
        ? s.free
        : p.priceEstimated
            ? '${groupThousands(p.priceMin!)}–${fmtMoney(p.priceMax!)}'
            : s.fromPrice('~${fmtMoney(p.cost)}');

/// Giá gọn cho thẻ nhỏ: "~120K".
String priceShort(S s, Place p) => !p.costKnown
    ? ''
    : p.cost == 0
        ? s.free
        : p.priceEstimated
            ? '~${p.priceMin! ~/ 1000}–${p.priceMax! ~/ 1000}K'
            : s.fromPrice('${(p.cost / 1000).round()}K');

/// Nút ♥ lưu địa điểm, đặt nổi trên ảnh.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.placeId, this.size = 20});

  final String placeId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = AppScope.of(context);
    final saved = state.isFavorite(placeId);
    return Material(
      color: Colors.white.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => state.toggleFavorite(placeId),
        child: Tooltip(
          message: saved ? s.unsaveTooltip : s.saveTooltip,
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: Icon(
                saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                key: ValueKey(saved),
                size: size,
                color: saved ? const Color(0xFFE53958) : const Color(0xFF1F2A44),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({required this.category});

  final String category;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(categoryIcon(category), size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Text(s.category(category),
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

/// Thẻ địa điểm lớn (ảnh 16:9) cho danh sách dọc.
class PlaceCard extends StatelessWidget {
  const PlaceCard({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final p = place;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openPlace(context, p),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PlacePhoto(id: p.id, category: p.category),
                  Positioned(left: 10, top: 10, child: _CategoryBadge(category: p.category)),
                  Positioned(right: 8, top: 8, child: FavoriteButton(placeId: p.id)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      RatingOrCity(place: p),
                      const SizedBox(width: 10),
                      Icon(Icons.schedule_rounded, size: 14, color: scheme.onSurfaceVariant),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          hoursRange(s, p),
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.place_outlined, size: 14, color: scheme.onSurfaceVariant),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          p.address ?? p.city,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                      Text(priceText(s, p), style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thẻ nhỏ (rộng 200) cho các dải cuộn ngang, kiểu "vé" có răng cưa.
class PlaceTicket extends StatelessWidget {
  const PlaceTicket({super.key, required this.place, this.width = 200});

  final Place place;
  final double width;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final p = place;
    return SizedBox(
      width: width,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openPlace(context, p),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 120,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PlacePhoto(id: p.id, category: p.category),
                    Positioned(right: 6, top: 6, child: FavoriteButton(placeId: p.id, size: 16)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.cuisine != null ? s.cuisine(p.cuisine!) : s.category(p.category),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(p.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, height: 1.25)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(child: RatingOrCity(place: p, small: true)),
                        // Chưa có giá thì nhường hết chỗ cho tên thành phố.
                        if (priceShort(s, p).isNotEmpty)
                          Text(
                            priceShort(s, p),
                            style: TextStyle(fontSize: 12, color: scheme.primary, fontWeight: FontWeight.w800),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thẻ chuyến đi đã lên lịch.
class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.plan});

  final Plan plan;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final stops = plan.items.where((it) => it.isLearnable).length;
    final firstStop = plan.items.where((i) => i.isLearnable && i.refId != null).firstOrNull;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openPlan(context, plan),
        child: Row(
          children: [
            SizedBox(
              width: 110,
              height: 100,
              child: PlacePhoto(id: firstStop?.refId ?? cityPhotoId(plan.city ?? '', AppScope.of(context)), category: 'nature'),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(plan.title, style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('${fmtDate(plan.startDate)} · ${s.nDays(plan.days)}',
                        style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                    Text(s.stopsCount(stops), style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
            const Padding(padding: EdgeInsets.only(right: 8), child: Icon(Icons.chevron_right_rounded)),
          ],
        ),
      ),
    );
  }
}

/// Tiêu đề mục, có nút "Xem tất cả" tuỳ chọn.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.onSeeAll, this.padding = const EdgeInsets.fromLTRB(20, 26, 12, 10)});

  final String title;
  final VoidCallback? onSeeAll;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
        padding: padding,
        child: Row(
          children: [
            Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
            if (onSeeAll != null) TextButton(onPressed: onSeeAll, child: Text(S.of(context).seeAll)),
          ],
        ),
      );
}

/// ★ điểm đánh giá nếu có; địa danh chưa có đánh giá thì hiện tên thành phố.
class RatingOrCity extends StatelessWidget {
  const RatingOrCity({super.key, required this.place, this.small = false});

  final Place place;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final size = small ? 12.0 : 14.0;
    final rating = place.rating;
    if (rating != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: size + 2, color: const Color(0xFFF4A259)),
          const SizedBox(width: 2),
          Text(rating.toStringAsFixed(1), style: TextStyle(fontSize: size, fontWeight: FontWeight.w700)),
        ],
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.place_rounded, size: size + 1, color: scheme.primary),
        const SizedBox(width: 2),
        Flexible(
          child: Text(place.city,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: size, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

/// "07:00–21:00", hoặc "Mở cả ngày" với nơi mở 24/24 (OSM ghi 24/7).
String hoursRange(S s, Place p, {String sep = '–'}) => p.openMinute <= 0 && p.closeMinute >= 24 * 60
    ? s.open24h
    : '${fmtMinute(p.openMinute)}$sep${fmtMinute(p.closeMinute)}';
