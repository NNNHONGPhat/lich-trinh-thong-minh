import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';

/// Một hành động trong menu nhấn giữ.
class ItemAction {
  const ItemAction({required this.icon, required this.label, required this.onTap, this.destructive = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;
}

/// Bọc một thẻ trong danh sách:
/// - Vuốt sang trái: hiện nền đỏ "Xoá", hỏi lại rồi xoá ([onDelete]); sau đó có nút "Hoàn tác".
/// - Nhấn giữ: rung nhẹ và mở menu dưới đáy màn hình với các [actions] (Sửa, Đổi tên, Xoá…).
class SwipeActions extends StatelessWidget {
  const SwipeActions({
    super.key,
    required this.itemKey,
    required this.name,
    required this.confirmText,
    required this.onDelete,
    required this.child,
    this.onUndo,
    this.actions = const [],
  });

  final Key itemKey;
  final String name;
  final String confirmText;
  final Future<void> Function() onDelete;
  final Future<void> Function()? onUndo;
  final List<ItemAction> actions;
  final Widget child;

  Future<bool> _confirm(BuildContext context) async {
    final s = S.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(confirmText),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: Text(s.cancel)),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Theme.of(c).colorScheme.error),
                onPressed: () => Navigator.pop(c, true),
                child: Text(s.delete),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _deleted(BuildContext context) async {
    final s = S.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await onDelete();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        // Thông báo có nút "Hoàn tác" mặc định đứng yên mãi: cho tự ẩn sau 3 giây.
        persist: false,
        duration: const Duration(seconds: 3),
        content: Text(s.deletedItem(name)),
        action: onUndo == null ? null : SnackBarAction(label: s.undo, onPressed: () => onUndo!()),
      ));
  }

  void _menu(BuildContext context) {
    HapticFeedback.mediumImpact();
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(sheet).textTheme.titleMedium),
            ),
            for (final a in actions)
              ListTile(
                leading: Icon(a.icon, color: a.destructive ? scheme.error : null),
                title: Text(a.label, style: TextStyle(color: a.destructive ? scheme.error : null)),
                onTap: () {
                  Navigator.pop(sheet);
                  a.onTap();
                },
              ),
            ListTile(
              leading: Icon(Icons.delete_outline_rounded, color: scheme.error),
              title: Text(s.delete, style: TextStyle(color: scheme.error)),
              onTap: () async {
                Navigator.pop(sheet);
                if (await _confirm(context) && context.mounted) await _deleted(context);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: itemKey,
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirm(context),
      onDismissed: (_) => _deleted(context),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(color: scheme.error, borderRadius: BorderRadius.circular(20)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(S.of(context).delete, style: TextStyle(color: scheme.onError, fontWeight: FontWeight.w700)),
            const SizedBox(width: 8),
            Icon(Icons.delete_outline_rounded, color: scheme.onError),
          ],
        ),
      ),
      child: GestureDetector(onLongPress: () => _menu(context), child: child),
    );
  }
}
