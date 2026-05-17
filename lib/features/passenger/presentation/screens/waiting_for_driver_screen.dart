import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/router/app_router.dart';
import 'package:share_drive/features/trip/domain/entities/trip_entity.dart';
import 'package:share_drive/features/trip/presentation/providers/trip_provider.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

class WaitingForDriverScreen extends ConsumerStatefulWidget {
  const WaitingForDriverScreen({super.key});

  @override
  ConsumerState<WaitingForDriverScreen> createState() =>
      _WaitingForDriverScreenState();
}

class _WaitingForDriverScreenState
    extends ConsumerState<WaitingForDriverScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  Timer? _mockTimer;
  int _searchSeconds = 0;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    // Mock: simulate a driver accepting after 6 seconds
    _startMockAcceptance();
    _startTimer();
  }

  void _startTimer() {
    _mockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _searchSeconds++);
    });
  }

  void _startMockAcceptance() {
    Future.delayed(const Duration(seconds: 6), () {
      if (!mounted) return;
      final trip = ref.read(tripProvider);
      if (trip?.status == TripStatus.requested) {
        ref.read(tripProvider.notifier).acceptTrip(
          driverId: 'driver_mock_001',
          driverName: 'Khaled Ibrahim',
          driverVehicle: 'Toyota Corolla 2022',
          driverPlate: 'أ ب ج 1234',
          driverRating: 4.8,
        );
        context.go(AppRoutes.activeTrip);
      }
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _mockTimer?.cancel();
    super.dispose();
  }

  void _cancelRide() {
    ref.read(tripProvider.notifier).cancelTrip();
    ref.read(tripProvider.notifier).clearTrip();
    context.go(AppRoutes.passengerHome);
  }

  @override
  Widget build(BuildContext context) {
    final trip = ref.watch(tripProvider);
    if (trip == null) return const SizedBox();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // ── Animated pulse ─────────────────────
              AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, __) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      ...List.generate(3, (i) {
                        final scale = 1.0 + (i + 1) * 0.25 * _pulseCtrl.value;
                        final opacity = (1 - _pulseCtrl.value * 0.5) / (i + 1);
                        return Transform.scale(
                          scale: scale,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primary.withOpacity(opacity * 0.3),
                            ),
                          ),
                        );
                      }),
                      Container(
                        width: 80,
                        height: 80,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.directions_car_rounded,
                            color: Colors.white, size: 36),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),

              Text('Finding your driver',
                  style: AppTextStyles.headingLarge),
              const SizedBox(height: 8),
              Text(
                'Searching nearby drivers...',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 6),
              Text(
                '${_searchSeconds}s',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textHint),
              ),
              const SizedBox(height: 40),

              // ── Trip summary card ──────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _RouteRow(
                      pickup: trip.pickupAddress,
                      destination: trip.destinationAddress,
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _InfoItem(
                          icon: Icons.route_outlined,
                          label: 'Distance',
                          value:
                              '${trip.estimatedDistanceKm.toStringAsFixed(1)} km',
                        ),
                        _InfoItem(
                          icon: Icons.timer_outlined,
                          label: 'Duration',
                          value: '${trip.estimatedDurationMin} min',
                        ),
                        _InfoItem(
                          icon: Icons.payments_outlined,
                          label: 'Fare',
                          value:
                              '${trip.estimatedFare.toStringAsFixed(0)} EGP',
                          valueColor: AppColors.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // ── Cancel button ──────────────────────
              AppButton(
                label: 'Cancel Ride',
                outlined: true,
                color: AppColors.error,
                onPressed: _cancelRide,
              ),
              const SizedBox(height: 12),
              Text(
                'No cancellation fee within the first 2 minutes',
                style: AppTextStyles.captionText,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RouteRow extends StatelessWidget {
  final String pickup;
  final String destination;
  const _RouteRow({required this.pickup, required this.destination});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Column(
          children: [
            const CircleAvatar(radius: 5, backgroundColor: AppColors.mapPickup),
            Container(width: 2, height: 28, color: AppColors.divider),
            const CircleAvatar(radius: 5, backgroundColor: AppColors.mapDestination),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(pickup, style: AppTextStyles.bodyMedium,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 14),
              Text(destination, style: AppTextStyles.bodyMedium,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  const _InfoItem(
      {required this.icon,
      required this.label,
      required this.value,
      this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(height: 4),
        Text(label,
            style: AppTextStyles.captionText),
        Text(value,
            style: AppTextStyles.labelMedium
                .copyWith(color: valueColor ?? AppColors.textPrimary)),
      ],
    );
  }
}
