/// The passenger's ride request — created before a driver accepts.
/// Distinct from TripEntity which represents an accepted + active trip.
class RideRequestEntity {
  final String id;
  final String passengerId;
  final String passengerName;

  final String pickupAddress;
  final String destinationAddress;
  final double pickupLat;
  final double pickupLng;
  final double destLat;
  final double destLng;

  final double estimatedFare;
  final double estimatedDistanceKm;
  final int estimatedDurationMin;

  final RideRequestStatus status;
  final DateTime createdAt;
  final String? selectedTier; // Economy / Comfort / XL

  const RideRequestEntity({
    required this.id,
    required this.passengerId,
    required this.passengerName,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.destLat,
    required this.destLng,
    required this.estimatedFare,
    required this.estimatedDistanceKm,
    required this.estimatedDurationMin,
    this.status = RideRequestStatus.searching,
    required this.createdAt,
    this.selectedTier,
  });

  RideRequestEntity copyWith({
    RideRequestStatus? status,
    double? estimatedFare,
    String? selectedTier,
  }) =>
      RideRequestEntity(
        id: id,
        passengerId: passengerId,
        passengerName: passengerName,
        pickupAddress: pickupAddress,
        destinationAddress: destinationAddress,
        pickupLat: pickupLat,
        pickupLng: pickupLng,
        destLat: destLat,
        destLng: destLng,
        estimatedFare: estimatedFare ?? this.estimatedFare,
        estimatedDistanceKm: estimatedDistanceKm,
        estimatedDurationMin: estimatedDurationMin,
        status: status ?? this.status,
        createdAt: createdAt,
        selectedTier: selectedTier ?? this.selectedTier,
      );
}

enum RideRequestStatus {
  searching,  // waiting for driver
  matched,    // driver found, not yet accepted
  accepted,   // driver accepted → becomes TripEntity
  cancelled,
  expired,    // no driver found in time
}
