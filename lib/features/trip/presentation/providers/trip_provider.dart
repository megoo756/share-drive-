import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_drive/features/trip/domain/entities/trip_entity.dart';

// ─────────────────────────────────────────────────────────
// Trip notifier — manages the active trip lifecycle
// ─────────────────────────────────────────────────────────
class TripNotifier extends StateNotifier<TripEntity?> {
  TripNotifier() : super(null);

  // ── Passenger: create new trip request ───────────────
  void requestTrip({
    required String passengerId,
    required String passengerName,
    required String pickupAddress,
    required String destinationAddress,
    required LatLng pickupLatLng,
    required LatLng destinationLatLng,
    required double estimatedFare,
    required double estimatedDistanceKm,
    required int estimatedDurationMin,
  }) {
    state = TripEntity(
      id: 'trip_${DateTime.now().millisecondsSinceEpoch}',
      passengerId: passengerId,
      passengerName: passengerName,
      pickupAddress: pickupAddress,
      destinationAddress: destinationAddress,
      pickupLatLng: pickupLatLng,
      destinationLatLng: destinationLatLng,
      estimatedFare: estimatedFare,
      estimatedDistanceKm: estimatedDistanceKm,
      estimatedDurationMin: estimatedDurationMin,
      status: TripStatus.requested,
      createdAt: DateTime.now(),
    );
  }

  // ── Driver: accept trip ───────────────────────────────
  void acceptTrip({
    required String driverId,
    required String driverName,
    required String driverVehicle,
    required String driverPlate,
    required double driverRating,
  }) {
    if (state == null) return;
    state = state!.copyWith(
      driverId: driverId,
      driverName: driverName,
      driverVehicle: driverVehicle,
      driverPlate: driverPlate,
      driverRating: driverRating,
      status: TripStatus.accepted,
      acceptedAt: DateTime.now(),
    );
  }

  // ── Driver: mark arrived at pickup ────────────────────
  void markArrived() {
    if (state == null) return;
    state = state!.copyWith(status: TripStatus.driverArrived);
  }

  // ── Driver: start trip ────────────────────────────────
  void startTrip() {
    if (state == null) return;
    state = state!.copyWith(
      status: TripStatus.started,
      startedAt: DateTime.now(),
    );
  }

  // ── Driver: complete trip ─────────────────────────────
  void completeTrip() {
    if (state == null) return;
    state = state!.copyWith(
      status: TripStatus.completed,
      finalFare: state!.estimatedFare,
      completedAt: DateTime.now(),
    );
  }

  // ── Cancel trip (either side) ─────────────────────────
  void cancelTrip() {
    if (state == null) return;
    state = state!.copyWith(status: TripStatus.cancelled);
  }

  // ── Clear after rating/dismiss ────────────────────────
  void clearTrip() => state = null;
}

// ─────────────────────────────────────────────────────────
// Provider
// ─────────────────────────────────────────────────────────
final tripProvider = StateNotifierProvider<TripNotifier, TripEntity?>(
  (ref) => TripNotifier(),
);

// ─────────────────────────────────────────────────────────
// Mock ride-requests pool (visible to all drivers)
// In production this would be a Firestore stream
// ─────────────────────────────────────────────────────────
class RideRequestsNotifier extends StateNotifier<List<TripEntity>> {
  RideRequestsNotifier() : super(_mockRequests());

  static List<TripEntity> _mockRequests() => [
    TripEntity(
      id: 'req_001',
      passengerId: 'pass_001',
      passengerName: 'Omar Ali',
      pickupAddress: 'Nasr City, Cairo',
      destinationAddress: 'Cairo International Airport',
      pickupLatLng: const LatLng(30.0626, 31.3419),
      destinationLatLng: const LatLng(30.1219, 31.4056),
      estimatedFare: 95.0,
      estimatedDistanceKm: 12.4,
      estimatedDurationMin: 28,
      status: TripStatus.requested,
      createdAt: DateTime.now().subtract(const Duration(minutes: 2)),
    ),
    TripEntity(
      id: 'req_002',
      passengerId: 'pass_002',
      passengerName: 'Layla Hassan',
      pickupAddress: 'Zamalek, Cairo',
      destinationAddress: 'Maadi, Cairo',
      pickupLatLng: const LatLng(30.0626, 31.2197),
      destinationLatLng: const LatLng(29.9602, 31.2569),
      estimatedFare: 60.0,
      estimatedDistanceKm: 8.1,
      estimatedDurationMin: 20,
      status: TripStatus.requested,
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    TripEntity(
      id: 'req_003',
      passengerId: 'pass_003',
      passengerName: 'Ahmed Samy',
      pickupAddress: 'Heliopolis, Cairo',
      destinationAddress: 'Downtown Cairo',
      pickupLatLng: const LatLng(30.0920, 31.3203),
      destinationLatLng: const LatLng(30.0444, 31.2357),
      estimatedFare: 75.0,
      estimatedDistanceKm: 10.2,
      estimatedDurationMin: 24,
      status: TripStatus.requested,
      createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
    ),
  ];

  void addRequest(TripEntity trip) {
    state = [trip, ...state];
  }

  void removeRequest(String tripId) {
    state = state.where((t) => t.id != tripId).toList();
  }

  void refresh() {
    state = _mockRequests();
  }
}

final rideRequestsProvider =
    StateNotifierProvider<RideRequestsNotifier, List<TripEntity>>(
  (ref) => RideRequestsNotifier(),
);
