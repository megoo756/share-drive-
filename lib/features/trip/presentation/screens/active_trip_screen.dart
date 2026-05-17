import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';


import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/router/app_router.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/features/trip/domain/entities/trip_entity.dart';
import 'package:share_drive/features/trip/presentation/providers/trip_provider.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';
import 'package:share_drive/shared/widgets/map_widget.dart';

class ActiveTripScreen extends ConsumerStatefulWidget {
  const ActiveTripScreen({super.key});

  @override
  ConsumerState<ActiveTripScreen> createState() => _ActiveTripScreenState();
}

class _ActiveTripScreenState extends ConsumerState<ActiveTripScreen> {
  Timer? _progressTimer;
  double _progress = 0;

  @override
  void initState() {
    super.initState();
    _startProgressSimulation();
  }

  void _startProgressSimulation() {
    _progressTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final trip = ref.read(tripProvider);
      if (trip?.status == TripStatus.started) {
        setState(() {
          _progress = (_progress + 1 / (trip!.estimatedDurationMin * 60))
              .clamp(0.0, 1.0);
        });
      }
    });
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
      body: Stack(
        children: [
          // ── Map ──────────────────────────────────────
          SizedBox.expand(
            child: MapWidget(
              pickupLat:  trip.pickupLatLng.lat,
              pickupLng:  trip.pickupLatLng.lng,
              destLat:    trip.destinationLatLng.lat,
              destLng:    trip.destinationLatLng.lng,
              routeProgress: _progress,
              theme: MapTheme.activeTrip,
            ),
          ),

          // ── Top status bar ───────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _StatusBanner(trip: trip),
            ),
          ),

          // ── Bottom panel ─────────────────────────────
          Positioned(
            left: 0, right: 0, bottom: 0,
            child: isDriver
                ? _DriverTripPanel(trip: trip, progress: _progress)
                : _PassengerTripPanel(trip: trip, progress: _progress),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────

// ─────────────────────────────────────────────────────────
class _StatusBanner extends StatelessWidget {
  final TripEntity trip;
  const _StatusBanner({required this.trip});

  Color get _color {
    switch (trip.status) {
      case TripStatus.accepted:      return AppColors.statusAccepted;
      case TripStatus.driverArrived: return AppColors.warning;
      case TripStatus.started:       return AppColors.statusStarted;
      default:                       return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 8)],
      ),
      child: Row(
        children: [
          Container(
            width: 10, height: 10,
            decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(trip.statusLabel, style: AppTextStyles.labelLarge),
          ),
          Text(
            '${trip.estimatedFare.toStringAsFixed(0)} EGP',
            style: AppTextStyles.labelLarge.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// PASSENGER bottom panel
// ─────────────────────────────────────────────────────────
class _PassengerTripPanel extends ConsumerWidget {
  final TripEntity trip;
  final double progress;
  const _PassengerTripPanel({required this.trip, required this.progress});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remaining = ((1 - progress) * trip.estimatedDurationMin).round();

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 20)],
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 36, height: 4,
              decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),

          // Progress bar
          if (trip.status == TripStatus.started) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Trip Progress', style: AppTextStyles.labelMedium),
                Text('~$remaining min left',
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textSecondary)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppColors.divider,
                color: AppColors.statusStarted,
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Driver info
          if (trip.driverName != null)
            _DriverInfoRow(trip: trip),

          const SizedBox(height: 16),

          // SOS + Chat row
          Row(children: [
            Expanded(
              child: AppButton(
                label: 'Chat',
                outlined: true,
                icon: Icons.chat_bubble_outline_rounded,
                onPressed: () => context.push(AppRoutes.chatScreen),
                height: 44,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppButton(
                label: 'SOS',
                outlined: true,
                color: AppColors.error,
                icon: Icons.sos_rounded,
                onPressed: () => _showSos(context),
                height: 44,
              ),
            ),
          ]),
        ],
      ),
    );
  }

  void _showSos(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Emergency SOS'),
        content: const Text('In a real app, this would call emergency services or share your live location with trusted contacts.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// DRIVER bottom panel
// ─────────────────────────────────────────────────────────
class _DriverTripPanel extends ConsumerWidget {
  final TripEntity trip;
  final double progress;
  const _DriverTripPanel({required this.trip, required this.progress});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 20)],
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 36, height: 4,
              decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),

          // Passenger info
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: Text(
                  trip.passengerName.isNotEmpty ? trip.passengerName[0] : '?',
                  style: AppTextStyles.headingSmall.copyWith(color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trip.passengerName, style: AppTextStyles.labelLarge),
                    Text(trip.destinationAddress,
                        style: AppTextStyles.bodySmall
                            .copyWith(color: AppColors.textSecondary),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              StatusChip(
                label: '${trip.estimatedFare.toStringAsFixed(0)} EGP',
                color: AppColors.driverColor,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Action buttons based on status
          _DriverActionButtons(trip: trip),
        ],
      ),
    );
  }
}

class _DriverActionButtons extends ConsumerWidget {
  final TripEntity trip;
  const _DriverActionButtons({required this.trip});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (trip.status) {
      case TripStatus.accepted:
        return AppButton(
          label: 'I\'ve Arrived at Pickup',
          icon: Icons.location_on_rounded,
          color: AppColors.warning,
          onPressed: () => ref.read(tripProvider.notifier).markArrived(),
        );

      case TripStatus.driverArrived:
        return AppButton(
          label: 'Start Trip',
          icon: Icons.play_arrow_rounded,
          color: AppColors.statusStarted,
          onPressed: () => ref.read(tripProvider.notifier).startTrip(),
        );

      case TripStatus.started:
        return AppButton(
          label: 'Complete Trip',
          icon: Icons.flag_rounded,
          color: AppColors.driverColor,
          onPressed: () {
            ref.read(tripProvider.notifier).completeTrip();
            context.go(AppRoutes.tripCompleted);
          },
        );

      default:
        return const SizedBox();
    }
  }
}

// ─────────────────────────────────────────────────────────
class _DriverInfoRow extends StatelessWidget {
  final TripEntity trip;
  const _DriverInfoRow({required this.trip});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.driverColor.withOpacity(0.12),
            child: const Icon(Icons.person, color: AppColors.driverColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(trip.driverName ?? '', style: AppTextStyles.labelLarge),
                Text(
                  '${trip.driverVehicle ?? ''} · ${trip.driverPlate ?? ''}',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
              const SizedBox(width: 4),
              Text('${trip.driverRating ?? 5.0}',
                  style: AppTextStyles.labelMedium),
            ],
          ),
        ],
      ),
    );
  }
}
