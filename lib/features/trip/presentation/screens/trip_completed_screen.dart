import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/router/app_router.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/features/trip/presentation/providers/trip_provider.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

class TripCompletedScreen extends ConsumerWidget {
  const TripCompletedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = ref.watch(tripProvider);
    final isDriver = ref.watch(isDriverProvider);

    if (trip == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(isDriver ? AppRoutes.driverHome : AppRoutes.passengerHome);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),

              // ── Success icon ───────────────────────
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_rounded,
                      color: AppColors.success, size: 68),
                ),
              ),
              const SizedBox(height: 28),

              Text('Trip Completed!', style: AppTextStyles.displayMedium),
              const SizedBox(height: 8),
              Text(
                isDriver
                    ? 'Great job! Your earnings have been recorded.'
                    : 'You have arrived at your destination.',
                style: AppTextStyles.bodyLarge
                    .copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // ── Fare card ──────────────────────────
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _Row('Pickup', trip.pickupAddress),
                    const Divider(height: 20),
                    _Row('Destination', trip.destinationAddress),
                    const Divider(height: 20),
                    _Row('Distance',
                        '${trip.estimatedDistanceKm.toStringAsFixed(1)} km'),
                    const Divider(height: 20),
                    _Row('Duration', '${trip.estimatedDurationMin} min'),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Fare', style: AppTextStyles.headingSmall),
                        Text(
                          '${(trip.finalFare ?? trip.estimatedFare).toStringAsFixed(0)} EGP',
                          style: AppTextStyles.headingSmall
                              .copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // ── Actions ────────────────────────────
              if (!isDriver) ...[
                AppButton(
                  label: 'Rate Your Driver',
                  icon: Icons.star_rounded,
                  onPressed: () => context.go(
                    '${AppRoutes.rating}?tripId=${trip.id}',
                  ),
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Back to Home',
                  outlined: true,
                  onPressed: () {
                    ref.read(tripProvider.notifier).clearTrip();
                    context.go(AppRoutes.passengerHome);
                  },
                ),
              ] else ...[
                AppButton(
                  label: 'Back to Dashboard',
                  icon: Icons.home_rounded,
                  onPressed: () {
                    ref.read(tripProvider.notifier).clearTrip();
                    context.go(AppRoutes.driverHome);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary)),
        Flexible(
          child: Text(value,
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
