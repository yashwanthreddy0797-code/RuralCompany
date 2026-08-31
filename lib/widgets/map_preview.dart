import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// A stylised mock map. Real maps are intentionally out of scope for now; this
/// gives an honest, polished placeholder with a pin and service radius.
class MapPreview extends StatelessWidget {
  const MapPreview({
    super.key,
    this.height = 180,
    this.label,
    this.showRadius = true,
    this.showRoute = false,
  });

  final double height;
  final String? label;
  final bool showRadius;
  final bool showRoute;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _MapPainter(showRadius: showRadius, showRoute: showRoute),
          child: Stack(
            children: [
              if (label != null)
                Positioned(
                  left: 12,
                  top: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: AppShadows.sm,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.place_rounded, size: 15, color: AppColors.primary),
                        const SizedBox(width: 5),
                        Text(label!, style: AppText.caption.copyWith(
                          color: AppColors.ink, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              const Center(child: _Pin()),
            ],
          ),
        ),
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin();
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: AppShadows.md,
          ),
          child: const Icon(Icons.home_rounded, size: 18, color: Colors.white),
        ),
      ],
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({required this.showRadius, required this.showRoute});
  final bool showRadius;
  final bool showRoute;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFEAF1F0);
    canvas.drawRect(Offset.zero & size, bg);

    // Blocky "parcels".
    final block = Paint()..color = const Color(0xFFF3F6F5);
    for (double x = 0; x < size.width; x += 46) {
      for (double y = 0; y < size.height; y += 46) {
        if (((x + y) ~/ 46) % 2 == 0) {
          canvas.drawRect(Rect.fromLTWH(x + 3, y + 3, 40, 40), block);
        }
      }
    }

    // Roads.
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, size.height * 0.62),
        Offset(size.width, size.height * 0.38), road);
    canvas.drawLine(Offset(size.width * 0.35, 0),
        Offset(size.width * 0.6, size.height), road);

    final center = Offset(size.width / 2, size.height / 2);
    if (showRadius) {
      final ring = Paint()
        ..color = AppColors.primary.withValues(alpha: 0.12)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, size.shortestSide * 0.42, ring);
      final ringStroke = Paint()
        ..color = AppColors.primary.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(center, size.shortestSide * 0.42, ringStroke);
    }

    if (showRoute) {
      final path = Path()
        ..moveTo(size.width * 0.18, size.height * 0.85)
        ..quadraticBezierTo(size.width * 0.35, size.height * 0.4,
            center.dx, center.dy);
      final routePaint = Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, routePaint);
      final dot = Paint()..color = AppColors.warning;
      canvas.drawCircle(Offset(size.width * 0.18, size.height * 0.85), 6, dot);
      canvas.drawCircle(Offset(size.width * 0.18, size.height * 0.85), 6,
          Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2);
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) =>
      oldDelegate.showRadius != showRadius || oldDelegate.showRoute != showRoute;
}
