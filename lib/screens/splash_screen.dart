import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';

/// Logo app (assets/branding/logo.png — cùng hình với icon ngoài màn hình chính).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 88});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.26),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 24, offset: const Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.26),
        child: Image.asset('assets/branding/logo.png', fit: BoxFit.cover, filterQuality: FilterQuality.medium),
      ),
    );
  }
}

/// Màu thương hiệu (cùng tông với logo).
const brandGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF4F46E5), Color(0xFF7C3AED), Color(0xFFA83CE6)],
);

/// Màn chờ lúc mở app: nền màu thương hiệu, logo hiện dần lên, không có vòng quay.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: brandGradient),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Hai quầng sáng mờ trang trí.
            const Positioned(top: -120, left: -100, child: _Halo(size: 360, alpha: 0.18)),
            const Positioned(bottom: -140, right: -120, child: _Halo(size: 420, alpha: 0.12)),
            SafeArea(
              child: Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutBack,
                  builder: (_, v, child) => Opacity(
                    opacity: v.clamp(0.0, 1.0),
                    child: Transform.scale(scale: 0.85 + 0.15 * v, child: child),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppLogo(size: 112),
                      const SizedBox(height: 28),
                      Text(
                        s.appName,
                        textAlign: TextAlign.center,
                        style: text.headlineLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.tagline,
                        textAlign: TextAlign.center,
                        style: text.titleMedium?.copyWith(color: Colors.white.withValues(alpha: 0.82)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Halo extends StatelessWidget {
  const _Halo({required this.size, required this.alpha});

  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [Colors.white.withValues(alpha: alpha), Colors.white.withValues(alpha: 0)],
          ),
        ),
      );
}
