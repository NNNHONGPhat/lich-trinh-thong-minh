import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../settings.dart';
import '../ui/place_photo.dart';

/// Màn giới thiệu khi mở app lần đầu: vài trang lướt ngang, có nút Bỏ qua / Tiếp.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  /// Ảnh thật cho từng trang: buổi sáng trên đồi chè, phố cổ Hội An, bình minh hồ Tuyền Lâm.
  static const _photos = ['dl-cau-dat', 'city-hoian', 'dl-tuyen-lam'];

  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next(int count) {
    if (_page >= count - 1) {
      widget.onDone();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final settings = SettingsScope.of(context);
    final pages = s.introPages;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isLast = _page == pages.length - 1;

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: pages.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (context, i) {
                    final (icon, title, body) = pages[i];
                    return Column(
                      children: [
                        Expanded(
                          flex: 10,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned.fill(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    bottom: Radius.circular(40),
                                  ),
                                  child: PlacePhoto(id: _photos[i % _photos.length]),
                                ),
                              ),
                              Positioned(
                                left: 28,
                                bottom: -30,
                                child: Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: scheme.secondary,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.18,
                                        ),
                                        blurRadius: 18,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    icon,
                                    color: scheme.onSecondary,
                                    size: 30,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 9,
                          // Cuộn được để không tràn trên màn hình nhỏ / chữ cỡ lớn.
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(28, 48, 28, 0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '0${i + 1} / 0${pages.length}',
                                  style: text.labelLarge?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(title, style: text.headlineMedium),
                                const SizedBox(height: 12),
                                Text(
                                  body,
                                  style: text.bodyLarge?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 8, 24, 20),
                  child: Row(
                    children: [
                      for (var i = 0; i < pages.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.only(right: 6),
                          width: i == _page ? 28 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _page ? scheme.primary : scheme.outline,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: () => _next(pages.length),
                        iconAlignment: IconAlignment.end,
                        icon: Icon(
                          isLast
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                        ),
                        label: Text(isLast ? s.getStarted : s.next),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Thanh trên cùng nằm đè lên phong cảnh.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  _LangToggle(
                    code: settings.locale.languageCode,
                    onChanged: (c) => settings.setLocale(Locale(c)),
                  ),
                  const Spacer(),
                  if (!isLast)
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF1F2A44),
                        backgroundColor: Colors.white.withValues(alpha: 0.7),
                      ),
                      onPressed: widget.onDone,
                      child: Text(s.skip),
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

class _LangToggle extends StatelessWidget {
  const _LangToggle({required this.code, required this.onChanged});

  final String code;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final c in const ['vi', 'en'])
            GestureDetector(
              onTap: () => onChanged(c),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: c == code
                      ? const Color(0xFF1F2A44)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  c.toUpperCase(),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: c == code ? Colors.white : const Color(0xFF1F2A44),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
