import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../ui/place_photo.dart';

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

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    const onScene = Colors.white;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const PlacePhoto(id: 'city-hoian'),
          // Phủ tối để chữ trắng nổi trên ảnh.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x99000000), Color(0x33000000), Color(0xB3000000)],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 72),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, child) => Opacity(
                    opacity: v,
                    child: Transform.translate(offset: Offset(0, 16 * (1 - v)), child: child),
                  ),
                  child: Column(
                    children: [
                      const AppLogo(size: 92),
                      const SizedBox(height: 20),
                      Text(
                        s.appName,
                        textAlign: TextAlign.center,
                        style: text.headlineLarge?.copyWith(color: onScene),
                      ),
                      const SizedBox(height: 8),
                      Text(s.tagline, style: text.titleMedium?.copyWith(color: onScene.withValues(alpha: 0.8))),
                    ],
                  ),
                ),
                const Spacer(),
                const Padding(
                  padding: EdgeInsets.only(bottom: 48),
                  child: SizedBox.square(
                    dimension: 26,
                    child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
