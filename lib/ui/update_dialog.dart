import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/strings.dart';
import '../services/update_checker.dart';

/// Hộp thoại "Có bản mới": bấm Cập nhật thì mở link tải APK (trình duyệt tải về,
/// người dùng mở file để cài đè).
Future<void> showUpdateDialog(BuildContext context, AppUpdate u) async {
  final s = S.of(context);
  final go = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      icon: const Icon(Icons.system_update_rounded),
      title: Text(s.updateTitle(u.version)),
      content: SingleChildScrollView(
        child: Text(u.notes.isEmpty ? s.updateBody : '${u.notes}\n\n${s.updateBody}'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s.updateLater)),
        FilledButton.icon(
          onPressed: () => Navigator.pop(c, true),
          icon: const Icon(Icons.download_rounded),
          label: Text(s.updateNow),
        ),
      ],
    ),
  );
  if (go == true) await launchUrl(Uri.parse(u.downloadUrl), mode: LaunchMode.externalApplication);
}
