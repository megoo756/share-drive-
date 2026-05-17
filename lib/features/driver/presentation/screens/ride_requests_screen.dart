import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/router/app_router.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/features/trip/domain/entities/trip_entity.dart';
import 'package:share_drive/features/trip/presentation/providers/trip_provider.dart';
import 'package:share_drive/features/driver/presentation/widgets/ride_request_card.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

class RideRequestsScreen extends ConsumerWidget {
  const RideRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requests = ref.watch(rideRequestsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Ride Requests'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(rideRequestsProvider.notifier).refresh(),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: requests.isEmpty
          ? const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'No requests yet',
              subtitle: 'Ride requests from passengers\nwill appear here.',
            )
          : RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () async {
                await Future.delayed(const Duration(milliseconds: 600));
                ref.read(rideRequestsProvider.notifier).refresh();
              },
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: requests.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => RideRequestCard(
                  trip: requests[i],
                  onAccept: () => _acceptRequest(context, ref, requests[i]),
                  onDecline: () => ref
                      .read(rideRequestsProvider.notifier)
                      .removeRequest(requests[i].id),
                ),
              ),
            ),
    );
  }

  void _acceptRequest(
      BuildContext context, WidgetRef ref, TripEntity trip) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _ConfirmSheet(
        trip: trip,
        onConfirm: () {
          final driver = ref.read(currentUserProvider)!;
          // Set this trip as active
          ref.read(tripProvider.notifier).requestTrip(
            passengerId: trip.passengerId,
            passengerName: trip.passengerName,
            pickupAddress: trip.pickupAddress,
            destinationAddress: trip.destinationAddress,
            pickupLatLng: trip.pickupLatLng,
            destinationLatLng: trip.destinationLatLng,
            estimatedFare: trip.estimatedFare,
            estimatedDistanceKm: trip.estimatedDistanceKm,
            estimatedDurationMin: trip.estimatedDurationMin,
          );
          ref.read(tripProvider.notifier).acceptTrip(
            driverId: driver.uid,
            driverName: driver.name,
            driverVehicle: driver.vehicleModel ?? 'Vehicle',
            driverPlate: driver.vehiclePlate ?? '—',
            driverRating: driver.rating,
          );
          // Remove from pool
          ref.read(rideRequestsProvider.notifier).removeRequest(trip.id);

          Navigator.pop(context); // close sheet
          context.go(AppRoutes.activeTrip);
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _ConfirmSheet extends StatelessWidget {
  final TripEntity trip;
  final VoidCallback onConfirm;

  const _ConfirmSheet({required this.trip, required this.onConfirm});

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
              decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),

          Text('Accept this ride?', style: AppTextStyles.headingMedium),
          const SizedBox(height: 6),
          Text(
            '${trip.passengerName} • ${trip.estimatedDistanceKm.toStringAsFixed(1)} km • ${trip.estimatedFare.toStringAsFixed(0)} EGP',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(trip.pickupAddress,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.mapPickup),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          Text('→ ${trip.destinationAddress}',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.mapDestination),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 28),

          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Decline',
                  outlined: true,
                  color: AppColors.textSecondary,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  label: 'Accept',
                  color: AppColors.driverColor,
                  onPressed: onConfirm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
