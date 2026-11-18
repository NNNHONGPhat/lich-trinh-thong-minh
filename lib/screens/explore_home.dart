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
import 'splash_screen.dart';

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
  final _hero = PageController(viewportFraction: 0.9);
  int _heroPage = 0;

  @override
  void initState() {
    super.initState();
    LocationService.current.addListener(_onLocation);
    LocationService.refresh();
  }

  void _onLocation() {
    if (!mounted) return;
    setState(() => _heroPage = 0);
    if (_hero.hasClients) _hero.jumpToPage(0);
  }

  @override
  void dispose() {
    LocationService.current.removeListener(_onLocation);
    _hero.dispose();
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
          // ---------- Đầu trang + lưới dịch vụ ----------
          SliverToBoxAdapter(
            child: Stack(
              children: [
                Container(
                  height: 300,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFE8603C), Color(0xFFF08A4B), Color(0xFFF4A259)],
                    ),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -40,
                        top: -30,
                        child: CircleAvatar(radius: 90, backgroundColor: Colors.white.withValues(alpha: 0.08)),
                      ),
                      Positioned(
                        left: -30,
                        bottom: 20,
                        child: CircleAvatar(radius: 60, backgroundColor: Colors.white.withValues(alpha: 0.06)),
                      ),
                    ],
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const AppLogo(size: 36),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                s.appName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: s.navSaved,
                              onPressed: () => widget.onOpenTab(3),
                              icon: const Icon(Icons.favorite_border_rounded, color: Colors.white),
                            ),
                            IconButton(
                              tooltip: s.navAccount,
                              onPressed: () => widget.onOpenTab(4),
                              icon: const Icon(Icons.account_circle_outlined, color: Colors.white),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _Pill(
                              icon: Icons.workspace_premium_rounded,
                              label: s.levelPill(state.stats.level, state.stats.xp),
                              onTap: () => widget.onOpenTab(1),
                            ),
                            _Pill(
                              icon: Icons.favorite_rounded,
                              label: '${state.favorites.length} ${s.navSaved.toLowerCase()}',
                              onTap: () => widget.onOpenTab(3),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Material(
                          elevation: 6,
                          shadowColor: Colors.black26,
                          color: scheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(22),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(6, 14, 6, 8),
                            child: LayoutBuilder(
                              builder: (context, c) {
                                final w = c.maxWidth / 5;
                                return Wrap(
                                  children: [
                                    for (final (icon, label, color, onTap) in services)
                                      SizedBox(width: w, child: _Service(icon: icon, label: label, color: color, onTap: onTap)),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ---------- Ô tìm kiếm ----------
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Material(
                color: scheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(28),
                elevation: 2,
                shadowColor: Colors.black12,
                child: InkWell(
                  borderRadius: BorderRadius.circular(28),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => PlaceListScreen(title: s.searchTrip, autofocus: true)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                    child: Row(
                      children: [
                        Icon(Icons.search_rounded, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(s.searchPlacesHint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: scheme.onSurfaceVariant)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ---------- Banner điểm đến kiểu website ----------
          SliverToBoxAdapter(child: SectionHeader(s.featuredDestinations)),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 230,
              child: PageView.builder(
                controller: _hero,
                itemCount: featured.length,
                onPageChanged: (i) => setState(() => _heroPage = i),
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: _CityHero(
                    city: featured[i],
                    count: state.placesByCity[featured[i]]?.length ?? 0,
                    onExplore: () => _list(s.exploreCity(featured[i]), (p) => p.city == featured[i]),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < featured.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _heroPage ? 20 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: i == _heroPage ? scheme.primary : scheme.outline,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                ],
              ),
            ),
          ),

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
          if (foodCity != null && food.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: SectionHeader(
                s.whatToEat(foodCity),
                onSeeAll: () => _list(s.whatToEat(foodCity), (p) => p.city == foodCity && p.isFood),
              ),
            ),
            SliverToBoxAdapter(child: _TicketRow(places: food)),
          ],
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

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: Colors.white),
                const SizedBox(width: 6),
                Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
              ],
            ),
          ),
        ),
      );
}

class _Service extends StatelessWidget {
  const _Service({required this.icon, required this.label, required this.color, required this.onTap});

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color.withValues(alpha: 0.85), color],
                  ),
                  boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))],
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, height: 1.2),
              ),
            ],
          ),
        ),
      );
}

/// Banner điểm đến: ảnh lớn, tên thành phố chữ to như trang quảng bá du lịch.
class _CityHero extends StatelessWidget {
  const _CityHero({required this.city, required this.count, required this.onExplore});

  final String city;
  final int count;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Material(
        child: InkWell(
          onTap: onExplore,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PlacePhoto(id: cityPhotoId(city, AppScope.of(context))),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x33000000), Color(0x11000000), Color(0xB3000000)],
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                top: 34,
                child: Text(
                  city.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 46,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 6,
                    shadows: [Shadow(blurRadius: 18, color: Colors.black54)],
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 16,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(s.cityTagline(city).isNotEmpty ? s.cityTagline(city) : s.region(AppScope.of(context).regionByCity[city] ?? 'central'),
                              maxLines: 2,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                          Text(s.placesCount(count), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF1F2A44),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      onPressed: onExplore,
                      child: Text(s.exploreNow, style: const TextStyle(fontSize: 13)),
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
