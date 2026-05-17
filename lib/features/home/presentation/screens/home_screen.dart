import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/router/app_router.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/core/utils/location_utils.dart';
import 'package:share_drive/shared/providers/app_providers.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';
import 'package:share_drive/shared/widgets/map_widget.dart';
import 'package:share_drive/features/auth/domain/entities/app_user.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user     = ref.watch(currentUserProvider);
    final isDriver = ref.watch(isDriverModeProvider);
    final isDark   = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColorsDark.background : AppColors.background,
      body: Stack(
        children: [
          // ── Full screen map ───────────────────────────
          SizedBox.expand(
            child: MapWidget(
              theme: isDriver ? MapTheme.driver : MapTheme.passenger,
            ),
          ),

          // ── Top Bar ───────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  // Avatar
                  GestureDetector(
                    onTap: () => context.push(AppRoutes.profileScreen),
                    child: _Avatar(user: user, isDriver: isDriver),
                  ),
                  const SizedBox(width: 12),

                  // Search / Where to?
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        if (!isDriver) {
                          context.push(AppRoutes.requestRide);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColorsDark.surface
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black
                                  .withOpacity(isDark ? 0.3 : 0.1),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isDriver
                                  ? Icons.electric_bolt_rounded
                                  : Icons.search,
                              color: isDark
                                  ? AppColorsDark.textHint
                                  : AppColors.textHint,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              isDriver
                                  ? 'Driver mode — Tap to go online'
                                  : 'Where to?',
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: isDark
                                    ? AppColorsDark.textHint
                                    : AppColors.textHint,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Notifications
                  _IconBtn(
                    icon: Icons.notifications_outlined,
                    isDark: isDark,
                    onTap: () =>
                        context.push(AppRoutes.notificationsScreen),
                  ),
                ],
              ),
            ),
          ),

          // ── Mode Switch Banner ─────────────────────────
          Positioned(
            top: 100,
            left: 16,
            right: 16,
            child: _ModeSwitchBanner(isDriver: isDriver, ref: ref),
          ),

          // ── Bottom Panel ──────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: isDriver
                ? _DriverBottomPanel(user: user)
                : _RiderBottomPanel(user: user),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Mode switch banner
// ─────────────────────────────────────────────────────────
class _ModeSwitchBanner extends ConsumerWidget {
  final bool isDriver;
  final WidgetRef ref;
  const _ModeSwitchBanner({required this.isDriver, required this.ref});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => ref.read(appModeProvider.notifier).toggle(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isDriver
              ? (isDark ? AppColorsDark.driverColor : AppColors.driverColor)
                  .withOpacity(0.95)
              : (isDark ? AppColorsDark.primary : AppColors.primary)
                  .withOpacity(0.95),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: (isDriver
                      ? AppColors.driverColor
                      : AppColors.primary)
                  .withOpacity(0.35),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(
            isDriver
                ? Icons.drive_eta_rounded
                : Icons.person_rounded,
            color: Colors.white,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            isDriver ? 'Driver Mode' : 'Rider Mode',
            style: AppTextStyles.labelMedium
                .copyWith(color: Colors.white),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'Switch',
              style: AppTextStyles.labelSmall
                  .copyWith(color: Colors.white),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Rider Bottom Panel
// ─────────────────────────────────────────────────────────
class _RiderBottomPanel extends ConsumerWidget {
  final AppUser? user;
  const _RiderBottomPanel({this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColorsDark.surface : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.4 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // Handle
        Center(
          child: Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColorsDark.divider
                  : AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 16),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Good ${LocationUtils.greeting()}, ${user?.name.split(' ').first ?? ''}!',
              style: AppTextStyles.headingMedium,
            ),
            // Wallet balance chip
            GestureDetector(
              onTap: () => ref
                  .read(bottomNavIndexProvider.notifier)
                  .state = 4,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(children: [
                  const Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 14,
                      color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    '${(user?.walletBalance ?? 0).toStringAsFixed(0)} EGP',
                    style: AppTextStyles.labelSmall
                        .copyWith(color: AppColors.primary),
                  ),
                ]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Quick service buttons
        Row(children: [
          _ServiceBtn(
            icon: Icons.directions_car_rounded,
            label: 'Car Ride',
            color: AppColors.primary,
            onTap: () => context.push(AppRoutes.requestRide),
          ),
          const SizedBox(width: 12),
          _ServiceBtn(
            icon: Icons.electric_scooter_rounded,
            label: 'Scooter',
            color: const Color(0xFFFF8C42),
            onTap: () => ref
                .read(bottomNavIndexProvider.notifier)
                .state = 2,
          ),
          const SizedBox(width: 12),
          _ServiceBtn(
            icon: Icons.groups_rounded,
            label: 'Carpool',
            color: AppColors.driverColor,
            onTap: () => context.push(AppRoutes.carpoolHome),
          ),
          const SizedBox(width: 12),
          _ServiceBtn(
            icon: Icons.directions_bus_rounded,
            label: 'Bus',
            color: const Color(0xFF6C5CE7),
            onTap: () => context.push(AppRoutes.busHome),
          ),
        ]),
        const SizedBox(height: 16),

        // Main CTA
        AppButton(
          label: 'Request a Ride',
          icon: Icons.my_location_rounded,
          onPressed: () => context.push(AppRoutes.requestRide),
        ),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Driver Bottom Panel
// ─────────────────────────────────────────────────────────
class _DriverBottomPanel extends ConsumerWidget {
  final AppUser? user;
  const _DriverBottomPanel({this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark   = Theme.of(context).brightness == Brightness.dark;
    final isOnline = user?.isOnline ?? false;
    final bg = isDark ? AppColorsDark.surface : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.4 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Center(
          child: Container(
            width: 36, height: 4,
            decoration: BoxDecoration(
              color: isDark ? AppColorsDark.divider : AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 16),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Driver Dashboard',
                  style: AppTextStyles.headingMedium),
              Text(user?.vehicleModel ?? 'No vehicle set',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isDark
                        ? AppColorsDark.textSecondary
                        : AppColors.textSecondary,
                  )),
            ]),

            // Online toggle
            GestureDetector(
              onTap: () => ref.read(authProvider.notifier).toggleOnline(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isOnline
                      ? AppColors.driverColor
                      : (isDark
                          ? AppColorsDark.surfaceAlt
                          : AppColors.background),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: isOnline
                      ? [
                          BoxShadow(
                            color:
                                AppColors.driverColor.withOpacity(0.4),
                            blurRadius: 12,
                          )
                        ]
                      : [],
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isOnline
                          ? Colors.white
                          : (isDark
                              ? AppColorsDark.textHint
                              : AppColors.textHint),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isOnline ? 'Online' : 'Offline',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: isOnline
                          ? Colors.white
                          : (isDark
                              ? AppColorsDark.textSecondary
                              : AppColors.textSecondary),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (!isOnline)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColorsDark.surfaceAlt
                  : AppColors.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(children: [
              const Icon(Icons.wifi_off_rounded,
                  color: AppColors.textSecondary),
              const SizedBox(width: 12),
              Text(
                'Go online to receive ride requests',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isDark
                      ? AppColorsDark.textSecondary
                      : AppColors.textSecondary,
                ),
              ),
            ]),
          )
        else ...[
          // Stats
          Row(children: [
            const _DriverStat('0', 'Trips today'),
            const _DriverStat('0 EGP', 'Earned'),
            _DriverStat('${user?.rating ?? 5.0}★', 'Rating'),
          ]),
          const SizedBox(height: 14),
          AppButton(
            label: 'View Ride Requests',
            icon: Icons.list_alt_rounded,
            color: AppColors.driverColor,
            onPressed: () => context.push(AppRoutes.rideRequests),
          ),
        ],
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Helpers
// ─────────────────────────────────────────────────────────
class _Avatar extends StatelessWidget {
  final AppUser? user;
  final bool isDriver;
  const _Avatar({this.user, required this.isDriver});

  @override
  Widget build(BuildContext context) {
    final color =
        isDriver ? AppColors.driverColor : AppColors.primary;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
      child: user?.photoUrl != null
          ? ClipOval(
              child: Image.network(user!.photoUrl!, fit: BoxFit.cover))
          : Center(
              child: Text(
                user?.name.isNotEmpty == true
                    ? user!.name[0].toUpperCase()
                    : '?',
                style: AppTextStyles.headingSmall
                    .copyWith(color: color),
              ),
            ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final bool isDark;
  final VoidCallback onTap;
  const _IconBtn(
      {required this.icon, required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isDark ? AppColorsDark.surface : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.1),
              blurRadius: 10,
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 20,
          color: isDark ? AppColorsDark.textPrimary : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _ServiceBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ServiceBtn(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(label,
                style: AppTextStyles.labelSmall
                    .copyWith(color: color)),
          ]),
        ),
      ),
    );
  }
}

class _DriverStat extends StatelessWidget {
  final String value;
  final String label;
  const _DriverStat(this.value, this.label);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(children: [
        Text(value, style: AppTextStyles.headingSmall),
        Text(label, style: AppTextStyles.captionText),
      ]),
    );
  }
}
