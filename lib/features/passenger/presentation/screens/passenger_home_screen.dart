import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/router/app_router.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';
import 'package:share_drive/shared/widgets/map_widget.dart';

class PassengerHomeScreen extends ConsumerWidget {
  const PassengerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ── Map ──────────────────────────────────────
          const SizedBox.expand(
            child: MapWidget(theme: MapTheme.passenger),
          ),

          // ── Top bar ──────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(color: AppColors.cardShadow, blurRadius: 8)
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.menu_rounded),
                      onPressed: () => _showProfileSheet(context, ref),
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
                      icon: const Icon(Icons.account_balance_wallet_outlined),
                      onPressed: () => context.push(AppRoutes.walletScreen),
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => context.push(AppRoutes.requestRide),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: const [
                            BoxShadow(color: AppColors.cardShadow, blurRadius: 8)
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.search, color: AppColors.textHint, size: 20),
                            const SizedBox(width: 10),
                            Text('Where to?',
                                style: AppTextStyles.bodyMedium
                                    .copyWith(color: AppColors.textHint)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Bottom sheet ──────────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BottomPanel(
              userName: user?.name ?? '',
              onRequestRide: () => context.push(AppRoutes.requestRide),
              onTransportHub: () => context.push(AppRoutes.transportHub),
            ),
          ),
        ],
      ),
    );
  }

  void _showProfileSheet(BuildContext context, WidgetRef ref) {
    final user = ref.read(currentUserProvider);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _ProfileSheet(user: user, ref: ref),
    );
  }
}
// ─────────────────────────────────────────────────────────
class _BottomPanel extends StatelessWidget {
  final String userName;
  final VoidCallback onRequestRide;
  final VoidCallback onTransportHub;

  const _BottomPanel({
    required this.userName,
    required this.onRequestRide,
    required this.onTransportHub,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 20, offset: Offset(0, -4)),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              width: 36, height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          Text(
            'Good ${_greeting()}, ${userName.split(' ').first}!',
            style: AppTextStyles.headingMedium,
          ),
          const SizedBox(height: 4),
          Text('Where would you like to go?',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 20),

          // Quick destinations
          const Row(
            children: [
              _QuickDest(icon: Icons.home_outlined, label: 'Home'),
              SizedBox(width: 12),
              _QuickDest(icon: Icons.work_outline, label: 'Work'),
              SizedBox(width: 12),
              _QuickDest(icon: Icons.favorite_border, label: 'Saved'),
            ],
          ),
          const SizedBox(height: 20),

          AppButton(
            label: 'Request a Ride',
            icon: Icons.directions_car_rounded,
            onPressed: onRequestRide,
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'All Transport Options',
            outlined: true,
            icon: Icons.grid_view_rounded,
            onPressed: onTransportHub,
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'morning';
    if (h < 17) return 'afternoon';
    return 'evening';
  }
}

class _QuickDest extends StatelessWidget {
  final IconData icon;
  final String label;
  const _QuickDest({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 22),
            const SizedBox(height: 4),
            Text(label, style: AppTextStyles.labelSmall),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _ProfileSheet extends StatelessWidget {
  final dynamic user;
  final WidgetRef ref;
  const _ProfileSheet({this.user, required this.ref});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 36, height: 4,
              decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),

          CircleAvatar(
            radius: 32,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: const Icon(Icons.person, color: AppColors.primary, size: 32),
          ),
          const SizedBox(height: 12),
          Text(user?.name ?? '', style: AppTextStyles.headingSmall),
          Text(user?.email ?? '', style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          const Divider(),

          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: Text('Sign Out', style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error)),
            onTap: () async {
              Navigator.pop(context);
              await ref.read(authProvider.notifier).logout();
            },
          ),
        ],
      ),
    );
  }
}
