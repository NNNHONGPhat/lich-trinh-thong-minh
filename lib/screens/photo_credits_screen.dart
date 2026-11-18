import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data/photos.dart';
import '../l10n/strings.dart';
import '../services/maps.dart';
import '../ui/place_photo.dart';

/// Ghi nguồn cho mọi ảnh dùng trong app (bắt buộc với giấy phép CC BY / CC BY-SA).
class PhotoCreditsScreen extends StatelessWidget {
  const PhotoCreditsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final names = {
      for (final list in state.placesByCity.values)
        for (final p in list) p.id: p.name,
      'city-dalat': 'Đà Lạt',
      'city-hoian': 'Hội An',
    };

    return Scaffold(
      appBar: AppBar(title: Text(s.photoCredits)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(s.photoCreditsNote, style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4)),
          const SizedBox(height: 8),
          Text('${s.osmCreditsNote}\n${s.osmAttribution}', style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4)),
          const SizedBox(height: 12),
          for (final p in allPhotos)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(width: 64, height: 48, child: PlacePhoto(id: p.id)),
                ),
                title: Text(names[p.id] ?? p.id, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(
                  '${p.author}\n${p.license}${p.illustrative ? ' · ${s.illustrativePhoto}' : ''}',
                  style: const TextStyle(fontSize: 12),
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                onTap: () => GoogleMaps.open(Uri.parse(p.source)),
              ),
            ),
        ],
      ),
    );
  }
}
