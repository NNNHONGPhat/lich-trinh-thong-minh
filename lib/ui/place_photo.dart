import 'package:material_ui/material_ui.dart';

import '../data/photos.dart';
import 'category_style.dart';

/// Ảnh thật của một địa điểm / thành phố (Wikimedia Commons, giấy phép tự do),
/// có lớp phủ tối nhẹ ở dưới để chữ trắng đọc rõ. Không có ảnh thì dùng
/// nền màu + biểu tượng theo loại địa điểm.
class PlacePhoto extends StatelessWidget {
  /// Tắt tải ảnh qua mạng (dùng trong test: môi trường test chặn mạng).
  static bool networkEnabled = true;

  const PlacePhoto({
    super.key,
    required this.id,
    this.category = 'nature',
    this.overlay = false,
    this.fit = BoxFit.cover,
  });

  /// id địa điểm (vd. `dl-ho-xuan-huong`) hoặc thành phố (`city-dalat`).
  final String id;
  final String category;

  /// Thêm dải tối ở dưới để đặt chữ lên ảnh.
  final bool overlay;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final photo = photoFor(id);
    final scheme = Theme.of(context).colorScheme;
    final fallback = PlaceArt(id: id, category: category);
    // Trong lúc tải: nền màu nhạt, tải xong thì ảnh hiện dần lên.
    Widget fadeIn(
      BuildContext context,
      Widget child,
      int? frame,
      bool wasSyncLoaded,
    ) {
      if (wasSyncLoaded) return child;
      return Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: scheme.surfaceContainerHigh),
          AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
            child: child,
          ),
        ],
      );
    }

    final image = photo == null
        ? fallback
        : photo.isRemote && !networkEnabled
        ? fallback
        : photo.isRemote
        // Ảnh địa danh cả nước: tải từ Wikimedia khi xem.
        ? Image.network(
            photo.url!,
            fit: fit,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, _, _) => fallback,
            frameBuilder: fadeIn,
          )
        : Image.asset(
            photo.asset,
            fit: fit,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, _, _) => fallback,
            frameBuilder: (context, child, frame, wasSyncLoaded) {
              if (wasSyncLoaded) return child;
              return Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: scheme.surfaceContainerHigh),
                  AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOut,
                    child: child,
                  ),
                ],
              );
            },
          );
    if (!overlay) return image;
    return Stack(
      fit: StackFit.expand,
      children: [
        image,
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.35, 1],
              colors: [Color(0x00000000), Color(0xB3000000)],
            ),
          ),
        ),
      ],
    );
  }
}

/// Dòng ghi nguồn ảnh (bắt buộc với giấy phép CC BY / CC BY-SA).
class PhotoCreditLine extends StatelessWidget {
  const PhotoCreditLine({super.key, required this.id, this.light = false});

  final String id;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final photo = photoFor(id);
    if (photo == null) return const SizedBox.shrink();
    final color = light
        ? Colors.white70
        : Theme.of(context).colorScheme.onSurfaceVariant;
    return Text(
      '📷 ${photo.credit}',
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 11, color: color),
    );
  }
}

/// Ô minh hoạ cho địa điểm chưa có ảnh chụp thật: dải màu theo loại địa điểm,
/// biểu tượng lớn và vài biểu tượng nhỏ làm hoạ tiết. Mỗi địa điểm lệch màu và
/// vị trí hoạ tiết một chút (theo id) nên các ô cạnh nhau không giống hệt nhau.
/// Không dùng lại ảnh của nơi khác để tránh hiểu nhầm.
class PlaceArt extends StatelessWidget {
  const PlaceArt({super.key, required this.id, required this.category});

  final String id;
  final String category;

  @override
  Widget build(BuildContext context) {
    final seed = id.codeUnits.fold(7, (a, b) => (a * 31 + b) & 0x7fffffff);
    final (c1, c2) = categoryGradient(category);
    final shift = ((seed % 21) - 10).toDouble(); // lệch sắc độ ±10°
    Color tint(Color c) {
      final h = HSLColor.fromColor(c);
      return h.withHue((h.hue + shift) % 360).toColor();
    }

    final icon = categoryIcon(category);
    final angle = (seed % 7) * 0.12 - 0.36;
    return LayoutBuilder(builder: (context, box) {
      final big = (box.biggest.shortestSide * 0.42).clamp(28.0, 96.0);
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(-1 + (seed % 5) * 0.2, -1),
            end: const Alignment(1, 1),
            colors: [tint(c1), tint(c2)],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Hoạ tiết: biểu tượng mờ lớn tràn mép.
            Positioned(
              right: -big * 0.35,
              bottom: -big * 0.3,
              child: Transform.rotate(
                angle: angle,
                child: Icon(icon, size: big * 2.2, color: Colors.white.withValues(alpha: 0.12)),
              ),
            ),
            Positioned(
              left: box.maxWidth * (0.08 + (seed % 3) * 0.05),
              top: box.maxHeight * 0.12,
              child: Icon(icon, size: big * 0.45, color: Colors.white.withValues(alpha: 0.18)),
            ),
            Center(
              child: Container(
                padding: EdgeInsets.all(big * 0.22),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                child: Icon(icon, size: big * 0.62, color: Colors.white),
              ),
            ),
          ],
        ),
      );
    });
  }
}
