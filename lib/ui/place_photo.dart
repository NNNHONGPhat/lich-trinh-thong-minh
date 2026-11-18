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
    final fallback = Container(
      color: scheme.primaryContainer,
      alignment: Alignment.center,
      child: Icon(
        categoryIcon(category),
        size: 40,
        color: scheme.onPrimaryContainer.withValues(alpha: 0.6),
      ),
    );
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
