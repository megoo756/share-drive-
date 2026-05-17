import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/router/app_router.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';
import 'package:share_drive/shared/widgets/map_widget.dart';
import 'package:share_drive/features/driver/presentation/widgets/earnings_summary_card.dart';

class DriverHomeScreen extends ConsumerWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final isOnline = user?.isOnline ?? false;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Map ─────────────────────────────────────
          SizedBox.expand(
            child: MapWidget(theme: isOnline ? MapTheme.driver : MapTheme.passenger),
          ),

          // ── Top bar ─────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 8)],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.menu_rounded),
                      onPressed: () => _showMenu(context, ref),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 8)],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.notifications_outlined),
                      onPressed: () => context.push(AppRoutes.notificationsScreen),
                    ),
                  ),
                  const Spacer(),
                  // Online toggle
                  GestureDetector(
                    onTap: () => ref.read(authProvider.notifier).toggleOnline(),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isOnline ? AppColors.driverColor : AppColors.textSecondary,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: (isOnline ? AppColors.driverColor : Colors.grey)
                                .withOpacity(0.3),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8, height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isOnline ? 'Online' : 'Offline',
                            style: AppTextStyles.labelMedium
                                .copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Bottom panel ────────────────────────────
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: _DriverBottomPanel(isOnline: isOnline),
          ),
        ],
      ),
    );
  }

  void _showMenu(BuildContext context, WidgetRef ref) {
    final user = ref.read(currentUserProvider);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 36, height: 4,
                decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.driverColor.withOpacity(0.12),
                  child: const Icon(Icons.person, color: AppColors.driverColor, size: 28),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?.name ?? '', style: AppTextStyles.headingSmall),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                        const SizedBox(width: 4),
                        Text('${user?.rating ?? 5.0}',
                            style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.directions_car_outlined),
              title: const Text('My Vehicle'),
              subtitle: Text(user?.vehicleModel ?? 'Not set'),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.error),
              title: Text('Sign Out',
                  style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error)),
              onTap: () async {
                Navigator.pop(context);
                await ref.read(authProvider.notifier).logout();
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────
class _DriverBottomPanel extends ConsumerWidget {
  final bool isOnline;
  const _DriverBottomPanel({required this.isOnline});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 20, offset: Offset(0, -4))],
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 36, height: 4,
              decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),

          if (!isOnline) ...[
            const EmptyState(
              icon: Icons.wifi_off_rounded,
              title: 'You are offline',
              subtitle: 'Go online to start receiving ride requests',
            ),
          ] else ...[
            // Stats card
            GestureDetector(
              onTap: () {},
              child: const EarningsSummaryCard(
                tripsToday: 0,
                earningsToday: 0,
                rating: 5.0,
              ),
            ),
            const SizedBox(height: 20),

            AppButton(
              label: 'View Ride Requests',
              icon: Icons.list_alt_rounded,
              onPressed: () => context.push(AppRoutes.rideRequests),
            ),
          ],
        ],
      ),
    );
  }
}

