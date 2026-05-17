import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_drive/features/transport/scooter/domain/entities/scooter_entity.dart';

// ─────────────────────────────────────────────────────────
// Active scooter trip (passenger side)
// ─────────────────────────────────────────────────────────
class ScooterTripNotifier extends StateNotifier<ScooterTripEntity?> {
  ScooterTripNotifier() : super(null);

  void requestTrip({
    required String passengerId,
    required String passengerName,
    required String pickupAddress,
    required String destinationAddress,
    required double pickupLat, required double pickupLng,
    required double destLat, required double destLng,
    required double estimatedFare,
    required double distanceKm,
    required int durationMin,
  }) {
    state = ScooterTripEntity(
      id: 'sc_${DateTime.now().millisecondsSinceEpoch}',
      passengerId: passengerId,
      passengerName: passengerName,
      pickupAddress: pickupAddress,
      destinationAddress: destinationAddress,
      pickupLat: pickupLat, pickupLng: pickupLng,
      destLat: destLat, destLng: destLng,
      estimatedFare: estimatedFare,
      distanceKm: distanceKm,
      durationMin: durationMin,
      commission: 2.0,
      status: ScooterTripStatus.requested,
      createdAt: DateTime.now(),
    );
  }

  void acceptTrip({
    required String driverId,
    required String driverName,
    required String scooterModel,
    required String plateNumber,
    required double driverRating,
  }) {
    if (state == null) return;
    state = state!.copyWith(
      driverId: driverId, driverName: driverName,
      scooterModel: scooterModel, plateNumber: plateNumber,
      driverRating: driverRating,
      status: ScooterTripStatus.accepted,
      acceptedAt: DateTime.now(),
    );
  }

  void markArrived() {
    if (state == null) return;
    state = state!.copyWith(status: ScooterTripStatus.driverArrived);
  }

  void startTrip() {
    if (state == null) return;
    state = state!.copyWith(
      status: ScooterTripStatus.started,
      startedAt: DateTime.now(),
    );
  }

  void completeTrip() {
    if (state == null) return;
    state = state!.copyWith(
      status: ScooterTripStatus.completed,
      finalFare: state!.estimatedFare,
      completedAt: DateTime.now(),
    );
  }

  void cancelTrip() {
    if (state == null) return;
    state = state!.copyWith(status: ScooterTripStatus.cancelled);
  }

  void clearTrip() => state = null;
}

final scooterTripProvider =
    StateNotifierProvider<ScooterTripNotifier, ScooterTripEntity?>(
  (ref) => ScooterTripNotifier(),
);

// ─────────────────────────────────────────────────────────
// Scooter ride requests pool (driver side)
// ─────────────────────────────────────────────────────────
class ScooterRequestsNotifier extends StateNotifier<List<ScooterTripEntity>> {
  ScooterRequestsNotifier() : super(MockScooterRequests.requests);

  void refresh() => state = MockScooterRequests.requests;
  void removeRequest(String id) =>
      state = state.where((r) => r.id != id).toList();
}

final scooterRequestsProvider =
    StateNotifierProvider<ScooterRequestsNotifier, List<ScooterTripEntity>>(
  (ref) => ScooterRequestsNotifier(),
);
