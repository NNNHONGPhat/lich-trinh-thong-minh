import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../models/place.dart';
import '../ui/travel_widgets.dart';
import '../utils/text.dart';

/// Danh sách địa điểm có ô tìm kiếm (không dấu), lọc theo thành phố / loại.
class PlaceListScreen extends StatefulWidget {
  const PlaceListScreen({
    super.key,
    required this.title,
    this.filter,
    this.initialQuery = '',
    this.autofocus = false,
  });

  final String title;
  final bool Function(Place p)? filter;
  final String initialQuery;
  final bool autofocus;

  @override
  State<PlaceListScreen> createState() => _PlaceListScreenState();
}

class _PlaceListScreenState extends State<PlaceListScreen> {
  late final TextEditingController _query = TextEditingController(text: widget.initialQuery);

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  static bool matches(Place p, String q) {
    final words = foldVietnamese(q.trim()).split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    final hay = foldVietnamese(
        '${p.name} ${p.city} ${p.address ?? ''} ${p.description} ${p.category} ${p.cuisine ?? ''}');
    return words.every(hay.contains);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final q = _query.text;
    final folded = foldVietnamese(q.trim());
    bool hit(Place p) =>
        folded.isEmpty || matches(p, q) || foldVietnamese(s.category(p.category)).contains(folded) ||
        (p.cuisine != null && foldVietnamese(s.cuisine(p.cuisine!)).contains(folded));
    final results = [
      for (final p in state.allPlaces)
        if ((widget.filter?.call(p) ?? true) && hit(p)) p,
    ]..sort((a, b) => b.rank.compareTo(a.rank));

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          TextField(
            controller: _query,
            autofocus: widget.autofocus,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: s.searchPlacesHint,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: q.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(_query.clear),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          if (q.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(s.resultsFor(q.trim()), style: TextStyle(color: scheme.onSurfaceVariant)),
            ),
          if (results.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(s.noResults, textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant)),
            ),
          for (final p in results)
            Padding(padding: const EdgeInsets.only(bottom: 14), child: PlaceCard(place: p)),
        ],
      ),
    );
  }
}
