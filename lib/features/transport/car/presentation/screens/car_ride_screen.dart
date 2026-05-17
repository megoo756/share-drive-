import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/router/app_router.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/features/trip/domain/entities/trip_entity.dart';
import 'package:share_drive/features/trip/presentation/providers/trip_provider.dart';
import 'package:share_drive/features/transport/car/domain/entities/car_ride_entity.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

class CarRideScreen extends ConsumerStatefulWidget {
  final String pickupAddress;
  final String destinationAddress;
  final double pickupLat;
  final double pickupLng;
  final double destLat;
  final double destLng;
  final double distanceKm;
  final int durationMin;

  const CarRideScreen({
    super.key,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.destLat,
    required this.destLng,
    required this.distanceKm,
    required this.durationMin,
  });

  @override
  ConsumerState<CarRideScreen> createState() => _CarRideScreenState();
}

class _CarRideScreenState extends ConsumerState<CarRideScreen> {
  int _selectedTier = 0;
  bool _requesting = false;

  double get _baseFare => widget.distanceKm * 8;
  double get _fare =>
      (_baseFare * CarFareTier.all[_selectedTier].multiplier).clamp(20, 600);

  Future<void> _confirmRide() async {
    setState(() => _requesting = true);
    await Future.delayed(const Duration(milliseconds: 500));

    final user = ref.read(currentUserProvider)!;
    ref.read(tripProvider.notifier).requestTrip(
      passengerId: user.uid,
      passengerName: user.name,
      pickupAddress: widget.pickupAddress,
      destinationAddress: widget.destinationAddress,
      pickupLatLng: LatLng(widget.pickupLat, widget.pickupLng),
      destinationLatLng: LatLng(widget.destLat, widget.destLng),
      estimatedFare: _fare,
      estimatedDistanceKm: widget.distanceKm,
      estimatedDurationMin: widget.durationMin,
    );

    if (!mounted) return;
    context.go(AppRoutes.waitingForDriver);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Choose Ride')),
      body: Column(
        children: [
          // ── Route summary ───────────────────────────
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Column(children: [
                  const CircleAvatar(radius: 5, backgroundColor: AppColors.mapPickup),
                  Container(width: 1.5, height: 26, color: AppColors.divider),
                  const CircleAvatar(radius: 5, backgroundColor: AppColors.mapDestination),
                ]),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.pickupAddress,
                          style: AppTextStyles.bodyMedium,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 12),
                      Text(widget.destinationAddress,
                          style: AppTextStyles.bodyMedium,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('${widget.distanceKm.toStringAsFixed(1)} km',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textSecondary)),
                  Text('${widget.durationMin} min',
                      style: AppTextStyles.labelSmall
                          .copyWith(color: AppColors.textSecondary)),
                ]),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('Select Ride Type', style: AppTextStyles.headingSmall),
          ),
          const SizedBox(height: 12),

          // ── Tier cards ──────────────────────────────
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: CarFareTier.all.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final tier = CarFareTier.all[i];
                final tierFare = (_baseFare * tier.multiplier).clamp(20.0, 600.0);
                final selected = _selectedTier == i;
                return GestureDetector(
                  onTap: () => setState(() => _selectedTier = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary.withOpacity(0.05)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                        width: selected ? 1.8 : 1,
                      ),
                      boxShadow: selected
                          ? [BoxShadow(
                              color: AppColors.primary.withOpacity(0.12),
                              blurRadius: 12, offset: const Offset(0, 4))]
                          : [const BoxShadow(
                              color: AppColors.cardShadow,
                              blurRadius: 4)],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 54, height: 54,
                          decoration: BoxDecoration(
                            color: (selected
                                    ? AppColors.primary
                                    : AppColors.background)
                                .withOpacity(selected ? 0.1 : 1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Text(tier.icon,
                                style: const TextStyle(fontSize: 28)),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Text(tier.name,
                                    style: AppTextStyles.headingSmall),
                                const SizedBox(width: 8),
                                StatusChip(
                                  label: tier.eta,
                                  color: AppColors.success,
                                  icon: Icons.access_time_rounded,
                                ),
                              ]),
                              const SizedBox(height: 4),
                              Text(
                                '${tier.seatsAvailable} seats  •  ${tier.name == 'Economy' ? 'Standard ride' : tier.name == 'Comfort' ? 'Premium vehicle' : 'Up to 6 passengers'}',
                                style: AppTextStyles.bodySmall
                                    .copyWith(color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        Column(crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                          Text(
                            '${tierFare.toStringAsFixed(0)} EGP',
                            style: AppTextStyles.headingSmall.copyWith(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ),
                          ),
                          if (selected)
                            const Icon(Icons.check_circle_rounded,
                                color: AppColors.primary, size: 18),
                        ]),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // ── CTA ─────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [BoxShadow(
                  color: AppColors.cardShadow, blurRadius: 16)],
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('${CarFareTier.all[_selectedTier].name} · Cash',
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.textSecondary)),
                    Text('${_fare.toStringAsFixed(0)} EGP',
                        style: AppTextStyles.headingLarge
                            .copyWith(color: AppColors.primary)),
                  ]),
                  StatusChip(
                    label: CarFareTier.all[_selectedTier].eta,
                    color: AppColors.success,
                    icon: Icons.directions_car_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              AppButton(
                label: 'Confirm ${CarFareTier.all[_selectedTier].name} Ride',
                icon: Icons.check_rounded,
                isLoading: _requesting,
                onPressed: _requesting ? null : _confirmRide,
              ),
            ]),
          ),
        ],
      ),
    );
  }
}
