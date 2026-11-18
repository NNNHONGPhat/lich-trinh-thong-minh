import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';

/// Chọn giờ bằng hai bánh xe cuộn (giờ 00–23, phút 00–59 từng phút một), có vạch chia
/// bên cạnh mỗi số để dễ dừng đúng phút lẻ như 07, 08. Trả về số phút trong ngày,
/// hoặc null nếu người dùng đóng.
Future<int?> showTimeWheel(BuildContext context, {required int initialMinute, String? title}) =>
    showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (_) => _TimeWheelSheet(initial: initialMinute.clamp(0, 24 * 60 - 1), title: title),
    );

class _TimeWheelSheet extends StatefulWidget {
  const _TimeWheelSheet({required this.initial, this.title});

  final int initial;
  final String? title;

  @override
  State<_TimeWheelSheet> createState() => _TimeWheelSheetState();
}

class _TimeWheelSheetState extends State<_TimeWheelSheet> {
  late int _hour = widget.initial ~/ 60;
  late int _minute = widget.initial % 60;
  // Bắt đầu ở giữa dải lặp để cuộn được cả hai chiều.
  late final _hourCtl = FixedExtentScrollController(initialItem: 24 * 50 + _hour);
  late final _minuteCtl = FixedExtentScrollController(initialItem: 60 * 50 + _minute);

  static const _itemExtent = 46.0;

  @override
  void dispose() {
    _hourCtl.dispose();
    _minuteCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    String two(int v) => v.toString().padLeft(2, '0');

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title ?? s.pickTime, style: text.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(
              '${two(_hour)}:${two(_minute)}',
              textAlign: TextAlign.center,
              style: text.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: scheme.primary),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: _itemExtent * 5,
              child: Stack(
                children: [
                  // Dải đánh dấu hàng đang chọn.
                  Center(
                    child: Container(
                      height: _itemExtent,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _Wheel(
                          controller: _hourCtl,
                          count: 24,
                          itemExtent: _itemExtent,
                          label: s.hourUnit,
                          majorEvery: 6,
                          format: two,
                          onChanged: (v) => setState(() => _hour = v),
                        ),
                      ),
                      Text(':', style: text.headlineMedium),
                      Expanded(
                        child: _Wheel(
                          controller: _minuteCtl,
                          count: 60,
                          itemExtent: _itemExtent,
                          label: s.minuteUnit,
                          majorEvery: 5,
                          format: two,
                          onChanged: (v) => setState(() => _minute = v),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, _hour * 60 + _minute),
                    child: Text(MaterialLocalizations.of(context).okButtonLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Một bánh xe số lặp vô tận. Mỗi hàng có vạch chia bên phải: vạch dài ở số chẵn
/// [majorEvery] (00, 05, 10… với phút), vạch ngắn ở các số lẻ còn lại.
class _Wheel extends StatelessWidget {
  const _Wheel({
    required this.controller,
    required this.count,
    required this.itemExtent,
    required this.label,
    required this.majorEvery,
    required this.format,
    required this.onChanged,
  });

  final FixedExtentScrollController controller;
  final int count;
  final double itemExtent;
  final String label;
  final int majorEvery;
  final String Function(int) format;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: itemExtent,
      diameterRatio: 1.6,
      perspective: 0.004,
      physics: const FixedExtentScrollPhysics(),
      onSelectedItemChanged: (i) {
        HapticFeedback.selectionClick();
        onChanged(i % count);
      },
      childDelegate: ListWheelChildLoopingListDelegate(
        children: [
          for (var v = 0; v < count; v++)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 48,
                  child: Text(
                    format(v),
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: v % majorEvery == 0 ? FontWeight.w800 : FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Vạch chia.
                Container(
                  width: v % majorEvery == 0 ? 18 : 9,
                  height: v % majorEvery == 0 ? 3 : 2,
                  decoration: BoxDecoration(
                    color: v % majorEvery == 0 ? scheme.primary : scheme.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(
                  width: 40,
                  child: Text(
                    ' $label',
                    style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
