import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/router/app_router.dart';
import 'package:share_drive/shared/providers/app_providers.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

// ── Drive type ────────────────────────────────────────────
enum DriveType { shared, private }

class DriveScreen extends ConsumerStatefulWidget {
  const DriveScreen({super.key});

  @override
  ConsumerState<DriveScreen> createState() => _DriveScreenState();
}

class _DriveScreenState extends ConsumerState<DriveScreen>
    with SingleTickerProviderStateMixin {
  DriveType _selected = DriveType.shared;
  late final AnimationController _ctrl;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDriver = ref.watch(isDriverModeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColorsDark.background : AppColors.background;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text(isDriver ? '🚗 Driver — Choose Mode' : '🚗 Drive'),
        automaticallyImplyLeading: false,
      ),
      body: FadeTransition(
        opacity: _fade,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Type selector ─────────────────────────
              Text('Select ride type',
                  style: AppTextStyles.headingLarge),
              const SizedBox(height: 6),
              Text(
                'Choose between shared rides with other passengers or a private ride for yourself.',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isDark
                      ? AppColorsDark.textSecondary
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),

              // ── Cards ─────────────────────────────────
              _TypeCard(
                type: DriveType.shared,
                selected: _selected == DriveType.shared,
                isDark: isDark,
                onTap: () => setState(() => _selected = DriveType.shared),
              ),
              const SizedBox(height: 14),
              _TypeCard(
                type: DriveType.private,
                selected: _selected == DriveType.private,
                isDark: isDark,
                onTap: () =>
                    setState(() => _selected = DriveType.private),
              ),
              const SizedBox(height: 28),

              // ── Service grid ──────────────────────────
              Text('Choose service',
                  style: AppTextStyles.headingSmall),
              const SizedBox(height: 14),
              _ServiceGrid(
                  driveType: _selected, isDriver: isDriver),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Type card (Shared / Private)
// ─────────────────────────────────────────────────────────
class _TypeCard extends StatelessWidget {
  final DriveType type;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;
  const _TypeCard(
      {required this.type,
      required this.selected,
      required this.isDark,
      required this.onTap});

  bool get _isShared => type == DriveType.shared;

  @override
  Widget build(BuildContext context) {
    final color = _isShared ? AppColors.primary : AppColors.driverColor;
    final surfaceColor =
        isDark ? AppColorsDark.surface : Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: selected
              ? color.withOpacity(isDark ? 0.15 : 0.06)
              : surfaceColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : (isDark ? AppColorsDark.border : AppColors.border),
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  )
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                    blurRadius: 8,
                  )
                ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                _isShared
                    ? Icons.group_rounded
                    : Icons.person_rounded,
                color: color,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(
                      _isShared ? 'Shared Ride' : 'Private Ride',
                      style: AppTextStyles.headingSmall,
                    ),
                    const SizedBox(width: 8),
                    if (_isShared)
                      const StatusChip(
                          label: 'Save up to 40%',
                          color: AppColors.success),
                  ]),
                  const SizedBox(height: 4),
                  Text(
                    _isShared
                        ? 'Share with other passengers going the same way. Cheaper fares, eco-friendly.'
                        : 'Your own private ride. Direct route, no stops, full comfort.',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: isDark
                          ? AppColorsDark.textSecondary
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? color : Colors.transparent,
                border: Border.all(
                    color: selected ? color : (isDark ? AppColorsDark.border : AppColors.border),
                    width: 2),
              ),
              child: selected
                  ? const Icon(Icons.check, size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Service grid
// ─────────────────────────────────────────────────────────
class _ServiceGrid extends ConsumerWidget {
  final DriveType driveType;
  final bool isDriver;
  const _ServiceGrid(
      {required this.driveType, required this.isDriver});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isShared = driveType == DriveType.shared;

    final services = isShared
        ? [
            const _Service('Carpool',     Icons.groups_rounded,          AppColors.driverColor,           AppRoutes.carpoolHome),
            const _Service('Bus',         Icons.directions_bus_rounded,   Color(0xFF6C5CE7),         AppRoutes.busHome),
            const _Service('Shared Car',  Icons.directions_car_rounded,   AppColors.primary,               AppRoutes.requestRide),
            const _Service('Scooter Pool',Icons.electric_scooter_rounded, Color(0xFFFF8C42),         AppRoutes.scooterHome),
          ]
        : [
            const _Service('Private Car', Icons.directions_car_filled_rounded, AppColors.primary,         AppRoutes.requestRide),
            const _Service('Comfort',     Icons.airline_seat_recline_extra_rounded, Color(0xFF6C5CE7), AppRoutes.requestRide),
            const _Service('XL Ride',     Icons.airport_shuttle_rounded,  AppColors.accent,                AppRoutes.requestRide),
            const _Service('Scooter',     Icons.electric_scooter_rounded, Color(0xFFFF8C42),         AppRoutes.scooterHome),
          ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.5,
      ),
      itemCount: services.length,
      itemBuilder: (_, i) => _ServiceTile(
          service: services[i], isDark: isDark),
    );
  }
}

class _Service {
  final String label;
  final IconData icon;
  final Color color;
  final String route;
  const _Service(this.label, this.icon, this.color, this.route);
}

class _ServiceTile extends StatelessWidget {
  final _Service service;
  final bool isDark;
  const _ServiceTile({required this.service, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(service.route),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColorsDark.surface : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: service.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(service.icon, color: service.color, size: 20),
            ),
            Text(service.label,
                style: AppTextStyles.labelLarge),
          ],
        ),
      ),
    );
  }
}
