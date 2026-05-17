import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/router/app_router.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

class TransportHubScreen extends ConsumerWidget {
  const TransportHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // ── Header ─────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Transport', style: AppTextStyles.displayMedium),
                    const SizedBox(height: 4),
                    Text('Choose how you want to travel',
                        style: AppTextStyles.bodyMedium
                            .copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // ── Mode grid ──────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.1,
                ),
                delegate: SliverChildListDelegate([
                  _ModeCard(
                    emoji: '🚗',
                    title: 'Car Ride',
                    subtitle: 'On-demand rides',
                    color: AppColors.passengerColor,
                    onTap: () => context.push(AppRoutes.passengerHome),
                  ),
                  _ModeCard(
                    emoji: '🚌',
                    title: 'Bus',
                    subtitle: 'Scheduled routes',
                    color: const Color(0xFF6C5CE7),
                    onTap: () => context.push(AppRoutes.busHome),
                  ),
                  _ModeCard(
                    emoji: '🛵',
                    title: 'Scooter',
                    subtitle: 'Rent & ride',
                    color: AppColors.accent,
                    onTap: () => context.push(AppRoutes.scooterHome),
                  ),
                  _ModeCard(
                    emoji: '🚘',
                    title: 'Carpool',
                    subtitle: 'Share a ride',
                    color: AppColors.driverColor,
                    onTap: () => context.push(AppRoutes.carpoolHome),
                  ),
                ]),
              ),
            ),

            // ── Recent trips section ────────────────────
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 28, 24, 12),
                child: SectionHeader(title: 'Recent Trips'),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const _RecentTripTile(
                    emoji: '🚗',
                    title: 'Downtown Cairo',
                    subtitle: 'Yesterday • 45 EGP',
                    color: AppColors.passengerColor,
                  ),
                  const SizedBox(height: 8),
                  const _RecentTripTile(
                    emoji: '🚌',
                    title: 'Nasr City → Downtown',
                    subtitle: '2 days ago • 8 EGP',
                    color: Color(0xFF6C5CE7),
                  ),
                  const SizedBox(height: 8),
                  const _RecentTripTile(
                    emoji: '🛵',
                    title: 'Scooter SC-1042',
                    subtitle: '3 days ago • 21 EGP',
                    color: AppColors.accent,
                  ),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _ModeCard extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ModeCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(emoji, style: const TextStyle(fontSize: 26)),
              ),
            ),
            const Spacer(),
            Text(title, style: AppTextStyles.headingSmall),
            const SizedBox(height: 2),
            Text(subtitle,
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _RecentTripTile extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;

  const _RecentTripTile({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.labelLarge),
                Text(subtitle,
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.textHint, size: 20),
        ],
      ),
    );
  }
}
