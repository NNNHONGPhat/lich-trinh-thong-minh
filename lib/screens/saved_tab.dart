import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../ui/travel_widgets.dart';

/// Tab "Đã lưu": địa điểm người dùng bấm ♥.
class SavedTab extends StatelessWidget {
  const SavedTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final saved = [
      for (final id in state.favorites) ?state.placeById(id),
    ]..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
          children: [
            Text(s.savedTitle, style: text.headlineMedium),
            const SizedBox(height: 16),
            if (saved.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 12),
                child: Column(
                  children: [
                    Icon(Icons.favorite_border_rounded, size: 56, color: scheme.outline),
                    const SizedBox(height: 12),
                    Text(s.savedEmpty, textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
            for (final p in saved) Padding(padding: const EdgeInsets.only(bottom: 14), child: PlaceCard(place: p)),
          ],
        ),
      ),
    );
  }
}
