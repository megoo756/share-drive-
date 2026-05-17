import 'package:flutter/material.dart';
import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';

/// Map widget placeholder.
///
/// HOW TO SWAP TO REAL GOOGLE MAPS:
/// 1. Add `google_maps_flutter` to pubspec.yaml
/// 2. Replace the placeholder Container with:
///
/// ```dart
/// GoogleMap(
///   initialCameraPosition: CameraPosition(
///     target: LatLng(initialLat, initialLng),
///     zoom: 14,
///   ),
///   markers: markers,
///   polylines: polylines,
///   myLocationEnabled: true,
///   myLocationButtonEnabled: false,
///   zoomControlsEnabled: false,
///   onMapCreated: onMapCreated,
/// )
/// ```
class MapWidget extends StatelessWidget {
  final double? pickupLat;
  final double? pickupLng;
  final double? destLat;
  final double? destLng;
  final double routeProgress;   // 0.0 – 1.0 for active trips
  final MapTheme theme;
  final Widget? overlay;        // optional overlay (status banner, etc.)

  const MapWidget({
    super.key,
    this.pickupLat,
    this.pickupLng,
    this.destLat,
    this.destLng,
    this.routeProgress = 0,
    this.theme = MapTheme.passenger,
    this.overlay,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // ── Placeholder map background ─────────────────
        CustomPaint(
          painter: _MapBackgroundPainter(
            theme: theme,
            progress: routeProgress,
            hasRoute: pickupLat != null && destLat != null,
          ),
        ),

        // ── Center label ───────────────────────────────
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.85),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(color: AppColors.cardShadow, blurRadius: 8)
              ],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.map_outlined,
                  size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Text('Map View',
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.textSecondary)),
            ]),
          ),
        ),

        // ── Optional overlay ───────────────────────────
        if (overlay != null) overlay!,
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
enum MapTheme { passenger, driver, activeTrip }

class _MapBackgroundPainter extends CustomPainter {
  final MapTheme theme;
  final double progress;
  final bool hasRoute;

  const _MapBackgroundPainter({
    required this.theme,
    required this.progress,
    required this.hasRoute,
  });

  Color get _baseColor {
    switch (theme) {
      case MapTheme.passenger:  return const Color(0xFFE8F0FE);
      case MapTheme.driver:     return const Color(0xFFE8F8F5);
      case MapTheme.activeTrip: return const Color(0xFFE3F2FD);
    }
  }

  Color get _gridColor {
    switch (theme) {
      case MapTheme.passenger:  return AppColors.primary;
      case MapTheme.driver:     return AppColors.driverColor;
      case MapTheme.activeTrip: return AppColors.primary;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Background gradient
    final bgPaint = Paint()
      ..shader = LinearGradient(
        colors: [_baseColor, _baseColor.withBlue((_baseColor.blue + 20).clamp(0, 255))],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Grid lines
    final gridPaint = Paint()
      ..color = _gridColor.withOpacity(0.07)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 40) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (!hasRoute) return;

    final start = Offset(size.width * 0.25, size.height * 0.65);
    final end   = Offset(size.width * 0.75, size.height * 0.25);

    // Route shadow
    canvas.drawLine(start, end,
        Paint()..color = _gridColor.withOpacity(0.15)..strokeWidth = 6..strokeCap = StrokeCap.round);

    // Remaining route
    canvas.drawLine(start, end,
        Paint()..color = _gridColor.withOpacity(0.3)..strokeWidth = 4..strokeCap = StrokeCap.round);

    // Completed route
    final progressEnd = Offset(
      start.dx + (end.dx - start.dx) * progress,
      start.dy + (end.dy - start.dy) * progress,
    );
    canvas.drawLine(start, progressEnd,
        Paint()..color = _gridColor..strokeWidth = 4..strokeCap = StrokeCap.round);

    // Pickup dot
    canvas.drawCircle(start, 9,
        Paint()..color = AppColors.mapPickup);
    canvas.drawCircle(start, 5,
        Paint()..color = Colors.white);

    // Destination dot
    canvas.drawCircle(end, 9,
        Paint()..color = AppColors.mapDestination);
    canvas.drawCircle(end, 5,
        Paint()..color = Colors.white);

    // Moving car dot
    if (progress > 0) {
      canvas.drawCircle(progressEnd, 12,
          Paint()..color = _gridColor.withOpacity(0.3));
      canvas.drawCircle(progressEnd, 8,
          Paint()..color = _gridColor);
    }
  }

  @override
  bool shouldRepaint(_MapBackgroundPainter old) =>
      old.progress != progress || old.theme != theme;
}
