import 'package:flutter/material.dart';
import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/utils/location_utils.dart';

/// Displays estimated fare, distance, and duration in a card.
/// Used in RequestRideScreen and CarRideScreen.
class FareEstimateCard extends StatelessWidget {
  final double fare;
  final double distanceKm;
  final int durationMin;
  final String? tierName;
  final bool showPaymentMethod;

  const FareEstimateCard({
    super.key,
    required this.fare,
    required this.distanceKm,
    required this.durationMin,
    this.tierName,
    this.showPaymentMethod = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 6),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  LocationUtils.formatFare(fare),
                  style: AppTextStyles.displayMedium
                      .copyWith(color: AppColors.primary),
                ),
                if (tierName != null)
                  Text(tierName!,
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary)),
              ]),
              if (showPaymentMethod)
                _PaymentBadge(),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Stat(
                icon: Icons.route_outlined,
                label: 'Distance',
                value: LocationUtils.formatDistance(distanceKm),
              ),
              Container(
                  width: 1, height: 32, color: AppColors.divider),
              _Stat(
                icon: Icons.access_time_rounded,
                label: 'Duration',
                value: LocationUtils.formatDuration(durationMin),
              ),
              Container(
                  width: 1, height: 32, color: AppColors.divider),
              const _Stat(
                icon: Icons.speed_outlined,
                label: 'Avg speed',
                value: '30 km/h',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaymentBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.success.withOpacity(0.3)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.payments_outlined,
            color: AppColors.success, size: 14),
        const SizedBox(width: 5),
        Text('Cash',
            style: AppTextStyles.labelSmall
                .copyWith(color: AppColors.success)),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Stat({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 18, color: AppColors.textSecondary),
      const SizedBox(height: 4),
      Text(value,
          style: AppTextStyles.labelMedium),
      Text(label,
          style: AppTextStyles.captionText),
    ]);
  }
}

// ─────────────────────────────────────────────────────────
/// Compact inline fare row — for lists and trip cards.
class FareRow extends StatelessWidget {
  final double fare;
  final double distanceKm;
  final int durationMin;

  const FareRow({
    super.key,
    required this.fare,
    required this.distanceKm,
    required this.durationMin,
  });

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      _Chip(Icons.payments_outlined,
          LocationUtils.formatFare(fare), AppColors.primary),
      const SizedBox(width: 8),
      _Chip(Icons.route_outlined,
          LocationUtils.formatDistance(distanceKm), AppColors.textSecondary),
      const SizedBox(width: 8),
      _Chip(Icons.timer_outlined,
          LocationUtils.formatDuration(durationMin), AppColors.textSecondary),
    ]);
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _Chip(this.icon, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 13, color: color),
      const SizedBox(width: 3),
      Text(label,
          style: AppTextStyles.labelSmall.copyWith(color: color)),
    ]);
  }
}
