import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../models/place.dart';
import '../services/location.dart';
import '../data/photos.dart';
import '../ui/place_photo.dart';
import '../ui/travel_widgets.dart';
import 'create_trip_screen.dart';
import 'destinations_screen.dart';
import 'place_list_screen.dart';

/// Trang chủ kiểu app du lịch: đầu trang màu hoàng hôn + lưới dịch vụ,
/// ô tìm kiếm, banner điểm đến lớn, các dải gợi ý có ảnh và phần giới thiệu.
class ExploreHome extends StatefulWidget {
  const ExploreHome({super.key, required this.onOpenTab});

  /// Chuyển sang tab khác (1 = Thói quen, 2 = Chuyến đi, 3 = Đã lưu, 4 = Tài khoản).
  final ValueChanged<int> onOpenTab;

  @override
  State<ExploreHome> createState() => _ExploreHomeState();
}

class _ExploreHomeState extends State<ExploreHome> {

  int _heroPage = 0;

  /// Ảnh lớn đầu trang tự đổi sang điểm đến nổi bật khác mỗi 7 giây.
  int _headerIndex = 0;
  Timer? _rotate;
  static const rotateEvery = Duration(seconds: 7);

  @override
  void initState() {
    super.initState();
    _startRotation();
    LocationService.current.addListener(_onLocation);
    LocationService.refresh();
  }

  void _startRotation() {
    _rotate?.cancel();
    _rotate = Timer.periodic(rotateEvery, (_) {
      if (mounted) setState(() => _headerIndex++);
    });
  }

  /// Vuốt ảnh đầu trang: sang trái = điểm đến tiếp theo, sang phải = điểm trước.
  void _swipeHeader(int step) {
    setState(() => _headerIndex += step);
    _startRotation();
  }

  void _onLocation() {
    if (!mounted) return;
    setState(() => _heroPage = 0);
  }

  @override
  void dispose() {
    _rotate?.cancel();
    LocationService.current.removeListener(_onLocation);
    super.dispose();
  }

  void _regions(String? region) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DestinationsScreen(initialRegion: region)),
      );

  void _list(String title, bool Function(Place) filter) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PlaceListScreen(title: title, filter: filter)),
      );

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final cities = state.cities;
    // Banner lớn: 8 điểm đến có nhiều địa danh nhất.
    final featured = [...cities]
      ..sort((a, b) => (state.placesByCity[b]?.length ?? 0).compareTo(state.placesByCity[a]?.length ?? 0));
    if (featured.length > 8) featured.removeRange(8, featured.length);
    final places = state.allPlaces;
    // Có vị trí: thành phố gần nhất lên đầu banner (các dải ăn uống / cà phê theo thành phố đó),
    // và dải "Gần bạn" gồm 10 nơi gần nhất trong bán kính 30 km.
    final here = LocationService.current.value;
    var nearby = <Place>[];
    if (here != null && places.isNotEmpty) {
      double d(Place p) => distanceKm(here.lat, here.lng, p.lat, p.lng);
      final byDistance = [...places]..sort((a, b) => d(a).compareTo(d(b)));
      nearby = byDistance.where((p) => d(p) <= 30).take(10).toList();
      final city = byDistance.first.city;
      if (d(byDistance.first) <= 60) {
        featured
          ..remove(city)
          ..insert(0, city);
        if (featured.length > 8) featured.removeLast();
      }
    }
    final interests = state.tripPrefs.interests;
    // Gợi ý: hợp sở thích, mỗi thành phố một nơi để đa dạng.
    final liked = [
      for (final p in places)
        if (!p.isFood && interests.contains(p.category)) p,
    ]..sort((a, b) => b.rank.compareTo(a.rank));
    final seenCities = <String>{};
    final forYou = [
      for (final p in liked)
        if (seenCities.add(p.city)) p,
    ];
    // Nổi bật: nổi tiếng nhất, không lặp lại các nơi đã gợi ý ở trên.
    final shown = {for (final p in forYou.take(8)) p.id};
    final sights = [
      for (final p in places)
        if (!p.isFood && p.category != 'cafe' && !shown.contains(p.id)) p,
    ]..sort((a, b) => b.rank.compareTo(a.rank));
    final foodCity = featured.isEmpty ? null : featured[_heroPage.clamp(0, featured.length - 1)];
    final cityPlaces = state.placesByCity[foodCity] ?? const <Place>[];
    final food = [for (final p in cityPlaces) if (p.isFood) p];
    final cafes = [for (final p in cityPlaces) if (p.category == 'cafe') p];
    final parksMarkets = [for (final p in cityPlaces) if (p.category == 'park' || p.category == 'shopping') p];

    final services = <(IconData, String, Color, VoidCallback)>[
      (
        Icons.auto_awesome,
        s.svcPlanTrip,
        const Color(0xFFE8603C),
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateTripScreen())),
      ),
      (Icons.map_rounded, s.allDestinations, const Color(0xFF3A86C8), () => _regions(null)),
      (Icons.restaurant_rounded, s.category('food'), const Color(0xFFD9534F), () => _list(s.category('food'), (p) => p.isFood)),
      (Icons.local_cafe_rounded, s.category('cafe'), const Color(0xFF8B5E3C), () => _list(s.category('cafe'), (p) => p.category == 'cafe')),
      (Icons.nature_people_rounded, s.category('park'), const Color(0xFF43A047), () => _list(s.category('park'), (p) => p.category == 'park')),
      (Icons.storefront_rounded, s.category('shopping'), const Color(0xFFEF8D32), () => _list(s.category('shopping'), (p) => p.category == 'shopping')),
      (Icons.park_rounded, s.category('nature'), const Color(0xFF2A8C7F), () => _list(s.category('nature'), (p) => p.category == 'nature')),
      (Icons.account_balance_rounded, s.category('culture'), const Color(0xFF8A6BA8), () => _list(s.category('culture'), (p) => p.category == 'culture')),
      (Icons.beach_access_rounded, s.beachIslands, const Color(0xFF1E88B5), () => _list(s.beachIslands, (p) => p.category == 'relax')),
      (Icons.local_fire_department_rounded, s.popular, const Color(0xFFF4A259), () => _list(s.popular, (p) => p.rank >= 0.6)),
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ---------- Đầu trang: ảnh thật của điểm đến + ô tìm kiếm ----------
          SliverToBoxAdapter(
            child: _PhotoHeader(
              city: featured.isEmpty ? null : featured[_headerIndex % featured.length],
              // Khung đầu tiên là thành phố gần bạn (khi đã có vị trí).
              located: here != null && featured.isNotEmpty && _headerIndex % featured.length == 0,
              index: featured.isEmpty ? 0 : _headerIndex % featured.length,
              count: featured.length,
              onCity: (c) => _list(s.exploreCity(c), (p) => p.city == c),
              onSwipe: _swipeHeader,
              level: state.stats.level,
              onLevel: () => widget.onOpenTab(1),
              onSearch: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => PlaceListScreen(title: s.searchTrip, autofocus: true)),
              ),
            ),
          ),

          // ---------- Danh mục dạng chip ----------
          SliverToBoxAdapter(
            child: SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                itemCount: services.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final (icon, label, color, onTap) = services[i];
                  return _CategoryChip(icon: icon, label: label, color: color, onTap: onTap, highlighted: i == 0);
                },
              ),
            ),
          ),

          // ---------- Điểm đến dạng vòng tròn ----------
          SliverToBoxAdapter(child: SectionHeader(s.featuredDestinations, onSeeAll: () => _regions(null))),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 104,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: featured.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (context, i) => _CityCircle(
                  city: featured[i],
                  selected: featured[i] == foodCity,
                  onTap: () => featured[i] == foodCity
                      ? _list(s.exploreCity(featured[i]), (p) => p.city == featured[i])
                      : setState(() => _heroPage = i),
                ),
              ),
            ),
          ),

          // ---------- Ăn gì ở thành phố đang chọn: lưới 2 cột ----------
          if (foodCity != null && food.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: SectionHeader(
                s.whatToEat(foodCity),
                onSeeAll: () => _list(s.whatToEat(foodCity), (p) => p.city == foodCity && p.isFood),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.82,
                children: [for (final p in food.take(4)) _GridPlace(place: p)],
              ),
            ),
          ],

          if (nearby.isNotEmpty) ...[
            SliverToBoxAdapter(child: SectionHeader(s.nearYou)),
            SliverToBoxAdapter(child: _TicketRow(places: nearby)),
          ],

          // ---------- Thói quen hôm nay ----------
          SliverToBoxAdapter(child: _HabitStrip(onTap: () => widget.onOpenTab(1))),

          // ---------- Các dải gợi ý ----------
          if (forYou.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: SectionHeader(s.forYou, onSeeAll: () => _list(s.forYou, (p) => !p.isFood && interests.contains(p.category))),
            ),
            SliverToBoxAdapter(child: _TicketRow(places: forYou.take(8).toList())),
          ],
          SliverToBoxAdapter(
            child: SectionHeader(s.topSights, onSeeAll: () => _list(s.topSights, (p) => !p.isFood && p.category != 'cafe')),
          ),
          SliverToBoxAdapter(child: _TicketRow(places: sights.take(8).toList())),
          if (foodCity != null && cafes.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: SectionHeader(
                s.cafesIn(foodCity),
                onSeeAll: () => _list(s.cafesIn(foodCity), (p) => p.city == foodCity && p.category == 'cafe'),
              ),
            ),
            SliverToBoxAdapter(child: _TicketRow(places: cafes)),
          ],
          if (foodCity != null && parksMarkets.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: SectionHeader(
                s.parksMarketsIn(foodCity),
                onSeeAll: () => _list(
                  s.parksMarketsIn(foodCity),
                  (p) => p.city == foodCity && (p.category == 'park' || p.category == 'shopping'),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _TicketRow(places: parksMarkets)),
          ],

          // ---------- Vì sao chọn ----------
          SliverToBoxAdapter(
            child: _WhyUs(
              places: places.length,
              cities: cities.length,
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
              child: Text(s.photoCreditsNote,
                  textAlign: TextAlign.center, style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketRow extends StatelessWidget {
  const _TicketRow({required this.places});

  final List<Place> places;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 222,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: places.length,
          separatorBuilder: (_, _) => const SizedBox(width: 4),
          itemBuilder: (_, i) => PlaceTicket(place: places[i]),
        ),
      );
}

class _HabitStrip extends StatelessWidget {
  const _HabitStrip({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final today = state.habitsOn(now);
    final done = today.where((h) => h.checkedInOn(now)).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Material(
        color: scheme.secondary,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Text('🔥', style: TextStyle(fontSize: 26)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        today.isEmpty ? s.noHabitsStrip : s.todayHabitsStrip(done, today.length),
                        style: TextStyle(color: scheme.onSecondary, fontWeight: FontWeight.w700),
                      ),
                      if (today.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: done / today.length,
                            minHeight: 5,
                            backgroundColor: scheme.onSecondary.withValues(alpha: 0.15),
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: scheme.onSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Khối giới thiệu kiểu website du lịch: lý do chọn + số liệu thật của app.
class _WhyUs extends StatelessWidget {
  const _WhyUs({required this.places, required this.cities});

  final int places;
  final int cities;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    Widget feature(IconData icon, String title, String sub) => Expanded(
          child: Column(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(icon, color: const Color(0xFFF4A259)),
              ),
              const SizedBox(height: 8),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12.5)),
              const SizedBox(height: 2),
              Text(sub, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white60, fontSize: 11)),
            ],
          ),
        );
    Widget stat(String value) => Expanded(
          child: Text(value,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
        );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            const Positioned.fill(child: PlacePhoto(id: 'dl-cau-dat')),
            Positioned.fill(child: ColoredBox(color: const Color(0xFF1F2A44).withValues(alpha: 0.86))),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 22, 14, 20),
              child: Column(
                children: [
                  Text(s.whyUs,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      feature(Icons.auto_awesome, s.whySmart, s.whySmartSub),
                      feature(Icons.directions_rounded, s.whyMaps, s.whyMapsSub),
                      feature(Icons.photo_camera_outlined, s.whyPhotos, s.whyPhotosSub),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Divider(color: Colors.white.withValues(alpha: 0.15)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      stat(s.statPlaces(places)),
                      stat(s.statCities(cities)),
                      stat(s.statPhotos(placePhotoCount)),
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

/// Đầu trang kiểu C: ảnh thật của thành phố đang chọn, phủ tối, câu hỏi lớn và ô tìm kiếm trắng.
class _PhotoHeader extends StatelessWidget {
  const _PhotoHeader({
    required this.city,
    required this.located,
    required this.level,
    required this.onLevel,
    required this.onSearch,
    required this.onCity,
    required this.onSwipe,
    this.index = 0,
    this.count = 0,
  });

  final String? city;
  final bool located;
  final int index;
  final int count;
  final ValueChanged<String> onCity;
  final ValueChanged<int> onSwipe;
  final int level;
  final VoidCallback onLevel;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final top = MediaQuery.paddingOf(context).top;
    // Vuốt ngang để lướt qua lại giữa các điểm đến (vuốt dọc vẫn cuộn trang như thường).
    return GestureDetector(
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() < 150) return;
        onSwipe(v < 0 ? 1 : -1);
      },
      child: ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: SizedBox(
        height: 312 + top,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Ảnh đổi mờ dần sang điểm đến tiếp theo.
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 900),
              child: city == null
                  ? const SizedBox.expand()
                  : SizedBox.expand(
                      key: ValueKey(city),
                      child: PlacePhoto(id: cityPhotoId(city!, AppScope.of(context)), category: 'nature'),
                    ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x8C1A0F0A), Color(0x331A0F0A), Color(0xB31A0F0A)],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, top + 14, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(located ? s.yourArea : s.todaysPick,
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12)),
                            InkWell(
                              onTap: city == null ? null : () => onCity(city!),
                              child: Row(
                              children: [
                                const Icon(Icons.place_rounded, color: Colors.white, size: 18),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    city ?? s.appName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: onLevel,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            child: Text(s.level(level),
                                style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w800, fontSize: 13)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    s.homeHeadline,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                      letterSpacing: -0.5,
                    ),
                  ),
                  if (count > 1) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (var i = 0; i < count; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.only(right: 5),
                            width: i == index ? 18 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: i == index ? 0.95 : 0.45),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: onSearch,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                        child: Row(
                          children: [
                            const Icon(Icons.search_rounded, color: Color(0xFF7A6558)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                s.searchPlacesHint,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Color(0xFF7A6558), fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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

/// Chip danh mục: biểu tượng màu + nhãn. Chip đầu ("Lên lịch trình") tô màu cam.
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = highlighted ? scheme.onPrimary : scheme.onSurface;
    return Material(
      color: highlighted ? scheme.primary : scheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: highlighted ? BorderSide.none : BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: highlighted ? fg : color),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Điểm đến dạng ảnh tròn; thành phố đang chọn có viền cam. Bấm lần nữa để xem hết địa điểm.
class _CityCircle extends StatelessWidget {
  const _CityCircle({required this.city, required this.selected, required this.onTap});

  final String city;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 68,
              height: 68,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: selected ? scheme.primary : Colors.transparent, width: 3),
              ),
              child: ClipOval(child: PlacePhoto(id: cityPhotoId(city, AppScope.of(context)), category: 'nature')),
            ),
            const SizedBox(height: 6),
            Text(
              city,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, fontWeight: selected ? FontWeight.w800 : FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ô quán ăn trong lưới 2 cột: ảnh / ô minh hoạ phía trên, tên và thông tin ngắn phía dưới.
class _GridPlace extends StatelessWidget {
  const _GridPlace({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final p = place;
    final info = [
      if (p.cuisine != null) s.cuisine(p.cuisine!.split(';').first),
      if (p.rating != null) '★ ${p.rating!.toStringAsFixed(1)}',
    ].join(' · ');
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openPlace(context, p),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: PlacePhoto(id: p.id, category: p.category)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(
                    info.isEmpty ? p.city : info,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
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
