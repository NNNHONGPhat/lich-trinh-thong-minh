import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Bảng màu cho một cảnh phong cảnh.
class ScenePalette {
  const ScenePalette({
    required this.skyTop,
    required this.skyBottom,
    required this.sun,
    required this.hills,
    this.birds = const Color(0x661F2A44),
  });

  final Color skyTop;
  final Color skyBottom;
  final Color sun;

  /// Các lớp đồi từ xa đến gần.
  final List<Color> hills;
  final Color birds;

  static const sunrise = ScenePalette(
    skyTop: Color(0xFFFFA36C),
    skyBottom: Color(0xFFFFE2BF),
    sun: Color(0xFFFFF4DC),
    hills: [Color(0xFFF3A07A), Color(0xFFE2724C), Color(0xFFB9502F), Color(0xFF1F2A44)],
  );

  static const night = ScenePalette(
    skyTop: Color(0xFF151B2E),
    skyBottom: Color(0xFF3D3A5E),
    sun: Color(0xFFF6E7C8),
    hills: [Color(0xFF4A4670), Color(0xFF363457), Color(0xFF252740), Color(0xFF12161F)],
    birds: Color(0x55F6E7C8),
  );

  static const morning = ScenePalette(
    skyTop: Color(0xFF8FD3C8),
    skyBottom: Color(0xFFF2F7E8),
    sun: Color(0xFFFFF0B8),
    hills: [Color(0xFFA7D8B8), Color(0xFF6DB59A), Color(0xFF2A8C7F), Color(0xFF1F4F4A)],
  );

  static const dusk = ScenePalette(
    skyTop: Color(0xFF7A6BB0),
    skyBottom: Color(0xFFF7B7A3),
    sun: Color(0xFFFFE0C2),
    hills: [Color(0xFFB98AB5), Color(0xFF8A6BA8), Color(0xFF5B4B8A), Color(0xFF2B2550)],
  );

  static const all = [sunrise, morning, dusk];

  /// Mỗi thành phố một màu cố định, dùng cho ảnh bìa chuyến đi.
  static ScenePalette forKey(String key) => all[key.codeUnits.fold(0, (a, b) => a + b) % all.length];

  static ScenePalette themed(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? night : sunrise;
}

/// Phong cảnh vẽ tay bằng code: bầu trời, mặt trời, các lớp đồi và chim bay.
/// [seed] khác nhau cho ra dáng đồi khác nhau.
class Scenery extends StatelessWidget {
  const Scenery({super.key, required this.palette, this.seed = 1, this.sunX = 0.72, this.sunY = 0.38});

  final ScenePalette palette;
  final int seed;
  final double sunX;
  final double sunY;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _SceneryPainter(palette, seed, sunX, sunY),
        child: const SizedBox.expand(),
      );
}

class _SceneryPainter extends CustomPainter {
  _SceneryPainter(this.p, this.seed, this.sunX, this.sunY);

  final ScenePalette p;
  final int seed;
  final double sunX;
  final double sunY;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.skyTop, p.skyBottom],
        ).createShader(rect),
    );

    final sun = Offset(w * sunX, h * sunY);
    final r = min(w, h) * 0.13;
    canvas.drawCircle(
      sun,
      r * 2.6,
      Paint()..shader = RadialGradient(colors: [p.sun.withValues(alpha: 0.55), p.sun.withValues(alpha: 0)])
          .createShader(Rect.fromCircle(center: sun, radius: r * 2.6)),
    );
    canvas.drawCircle(sun, r, Paint()..color = p.sun);

    final rand = Random(seed);
    final layers = p.hills.length;
    for (var i = 0; i < layers; i++) {
      final t = i / (layers - 1);
      final baseY = h * (0.52 + 0.14 * t);
      final amp = h * (0.10 - 0.03 * t);
      final path = Path()..moveTo(0, h);
      path.lineTo(0, baseY + amp * (rand.nextDouble() - 0.5));
      const segments = 3;
      for (var k = 1; k <= segments; k++) {
        final x = w * k / segments;
        final cx = w * (k - 0.5) / segments + w * 0.08 * (rand.nextDouble() - 0.5);
        final cy = baseY - amp * (0.6 + rand.nextDouble());
        path.quadraticBezierTo(cx, cy, x, baseY + amp * (rand.nextDouble() - 0.5) * 0.8);
      }
      path
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(path, Paint()..color = p.hills[i]);
    }

    final bird = Paint()
      ..color = p.birds
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.2, w / 260)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final bx = w * (0.18 + 0.09 * i + 0.04 * rand.nextDouble());
      final by = h * (0.22 + 0.06 * rand.nextDouble() + (i == 1 ? -0.04 : 0));
      final s = w * (0.022 - 0.004 * i);
      final path = Path()
        ..moveTo(bx - s, by)
        ..quadraticBezierTo(bx - s / 2, by - s * 0.6, bx, by)
        ..quadraticBezierTo(bx + s / 2, by - s * 0.6, bx + s, by);
      canvas.drawPath(path, bird);
    }
  }

  @override
  bool shouldRepaint(_SceneryPainter old) =>
      old.p != p || old.seed != seed || old.sunX != sunX || old.sunY != sunY;
}
