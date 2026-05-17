import 'package:flutter/material.dart';
import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/utils/location_utils.dart';
import 'package:share_drive/features/trip/domain/entities/trip_entity.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

/// Full ride request card shown in the driver's requests feed.
/// Self-contained: handles its own accept/decline actions via callbacks.
class RideRequestCard extends StatelessWidget {
  final TripEntity trip;
  final VoidCallback onAccept;
  final VoidCallback? onDecline;

  const RideRequestCard({
    super.key,
    required this.trip,
    required this.onAccept,
    this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: AppColors.cardShadow,
              blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(children: [
        // ── Header ─────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(children: [
            _Avatar(name: trip.passengerName),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(trip.passengerName,
                    style: AppTextStyles.labelLarge),
                Text(
                  LocationUtils.timeAgo(trip.createdAt),
                  style: AppTextStyles.captionText,
                ),
              ]),
            ),
            StatusChip(
              label: LocationUtils.formatFare(trip.estimatedFare),
              color: AppColors.primary,
              icon: Icons.payments_outlined,
            ),
          ]),
        ),

        const Divider(height: 20),

        // ── Route ───────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Column(children: [
              const CircleAvatar(
                  radius: 4, backgroundColor: AppColors.mapPickup),
              Container(
                  width: 1.5, height: 28, color: AppColors.divider),
              const CircleAvatar(
                  radius: 4, backgroundColor: AppColors.mapDestination),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(trip.pickupAddress,
                    style: AppTextStyles.bodyMedium,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 14),
                Text(trip.destinationAddress,
                    style: AppTextStyles.bodyMedium,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ]),
            ),
          ]),
        ),

        // ── Stats + Actions ─────────────────────────────
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            _InfoChip(Icons.route_outlined,
                LocationUtils.formatDistance(trip.estimatedDistanceKm)),
            const SizedBox(width: 8),
            _InfoChip(Icons.timer_outlined,
                LocationUtils.formatDuration(trip.estimatedDurationMin)),
            const Spacer(),
            if (onDecline != null) ...[
              _ActionBtn(
                label: 'Decline',
                color: AppColors.textSecondary,
                filled: false,
                onTap: onDecline!,
              ),
              const SizedBox(width: 8),
            ],
            _ActionBtn(
              label: 'Accept',
              color: AppColors.driverColor,
              filled: true,
              onTap: onAccept,
            ),
          ]),
        ),
      ]),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  const _Avatar({required this.name});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 22,
      backgroundColor: AppColors.primary.withOpacity(0.1),
      child: Text(
        name.isNotEmpty ? name[0].toUpperCase() : '?',
        style: AppTextStyles.headingSmall.copyWith(color: AppColors.primary),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 13, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(label,
            style: AppTextStyles.labelSmall
                .copyWith(color: AppColors.textSecondary)),
      ]),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final Color color;
  final bool filled;
  final VoidCallback onTap;
  const _ActionBtn(
      {required this.label,
      required this.color,
      required this.filled,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: filled ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: filled ? color : AppColors.border, width: 1.2),
        ),
        child: Text(label,
            style: AppTextStyles.labelMedium.copyWith(
              color: filled ? Colors.white : AppColors.textSecondary,
            )),
      ),
    );
  }
}
