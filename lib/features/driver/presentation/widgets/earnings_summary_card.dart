import 'package:flutter/material.dart';
import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';

class EarningsSummaryCard extends StatelessWidget {
  final int tripsToday;
  final double earningsToday;
  final int tripsWeek;
  final double earningsWeek;
  final double rating;
  final bool showWeekly;

  const EarningsSummaryCard({
    super.key,
    required this.tripsToday,
    required this.earningsToday,
    this.tripsWeek = 0,
    this.earningsWeek = 0,
    required this.rating,
    this.showWeekly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.driverColor, Color(0xFF00836B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.driverColor.withOpacity(0.3),
            blurRadius: 16, offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.account_balance_wallet_rounded,
                color: Colors.white70, size: 18),
            const SizedBox(width: 6),
            Text(showWeekly ? 'This Week' : 'Today',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: Colors.white70)),
          ]),
          const SizedBox(height: 10),

          // Main earning
          Text(
            '${(showWeekly ? earningsWeek : earningsToday).toStringAsFixed(0)} EGP',
            style: AppTextStyles.displayMedium.copyWith(
                color: Colors.white, fontSize: 32),
          ),
          const SizedBox(height: 16),

          // Stats row
          Row(children: [
            _Stat(
              icon: Icons.directions_car_rounded,
              label: '${showWeekly ? tripsWeek : tripsToday} trips',
            ),
            const SizedBox(width: 20),
            _Stat(
              icon: Icons.star_rounded,
              label: '$rating ★',
            ),
            const SizedBox(width: 20),
            _Stat(
              icon: Icons.trending_up_rounded,
              label: showWeekly
                  ? '${tripsWeek > 0 ? (earningsWeek / tripsWeek).toStringAsFixed(0) : 0} EGP/trip'
                  : '${tripsToday > 0 ? (earningsToday / tripsToday).toStringAsFixed(0) : 0} EGP/trip',
            ),
          ]),

          // Weekly toggle hint
          if (!showWeekly) ...[
            const SizedBox(height: 14),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.info_outline,
                  color: Colors.white54, size: 14),
              const SizedBox(width: 6),
              Text('Tap card for weekly summary',
                  style: AppTextStyles.captionText
                      .copyWith(color: Colors.white54)),
            ]),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Stat({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: Colors.white70, size: 15),
      const SizedBox(width: 5),
      Text(label,
          style: AppTextStyles.labelSmall.copyWith(color: Colors.white)),
    ]);
  }
}
