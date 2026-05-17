// ─────────────────────────────────────────────────────────
// Scooter Trip — ride-hailing model (driver + passenger)
// Same flow as car: passenger requests → driver accepts
// ─────────────────────────────────────────────────────────
enum ScooterTripStatus {
  requested, accepted, driverArrived, started, completed, cancelled,
}

extension ScooterTripStatusX on ScooterTripStatus {
  String get label {
    switch (this) {
      case ScooterTripStatus.requested:     return 'Looking for scooter driver...';
      case ScooterTripStatus.accepted:      return 'Driver is on the way';
      case ScooterTripStatus.driverArrived: return 'Driver has arrived';
      case ScooterTripStatus.started:       return 'Trip in progress';
      case ScooterTripStatus.completed:     return 'Trip completed';
      case ScooterTripStatus.cancelled:     return 'Cancelled';
    }
  }
  bool get isActive =>
      this == ScooterTripStatus.accepted ||
      this == ScooterTripStatus.driverArrived ||
      this == ScooterTripStatus.started;
}

// ─────────────────────────────────────────────────────────
class ScooterTripEntity {
  final String id;
  final String passengerId;
  final String passengerName;
  final String? driverId;
  final String? driverName;
  final String? scooterModel;
  final String? plateNumber;
  final double? driverRating;

  final String pickupAddress;
  final String destinationAddress;
  final double pickupLat;
  final double pickupLng;
  final double destLat;
  final double destLng;

  final double estimatedFare;
  final double? finalFare;
  final double distanceKm;
  final int durationMin;
  final double commission; // platform earns 2 EGP

  final ScooterTripStatus status;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;

  const ScooterTripEntity({
    required this.id,
    required this.passengerId,
    required this.passengerName,
    this.driverId, this.driverName, this.scooterModel,
    this.plateNumber, this.driverRating,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.pickupLat, required this.pickupLng,
    required this.destLat, required this.destLng,
    required this.estimatedFare, this.finalFare,
    required this.distanceKm, required this.durationMin,
    this.commission = 2.0,
    this.status = ScooterTripStatus.requested,
    required this.createdAt,
    this.acceptedAt, this.startedAt, this.completedAt,
  });

  double get driverPayout => (finalFare ?? estimatedFare) - commission;

  ScooterTripEntity copyWith({
    String? driverId, String? driverName, String? scooterModel,
    String? plateNumber, double? driverRating, ScooterTripStatus? status,
    double? finalFare, DateTime? acceptedAt, DateTime? startedAt,
    DateTime? completedAt,
  }) => ScooterTripEntity(
    id: id, passengerId: passengerId, passengerName: passengerName,
    driverId: driverId ?? this.driverId,
    driverName: driverName ?? this.driverName,
    scooterModel: scooterModel ?? this.scooterModel,
    plateNumber: plateNumber ?? this.plateNumber,
    driverRating: driverRating ?? this.driverRating,
    pickupAddress: pickupAddress, destinationAddress: destinationAddress,
    pickupLat: pickupLat, pickupLng: pickupLng,
    destLat: destLat, destLng: destLng,
    estimatedFare: estimatedFare,
    finalFare: finalFare ?? this.finalFare,
    distanceKm: distanceKm, durationMin: durationMin,
    commission: commission,
    status: status ?? this.status,
    createdAt: createdAt,
    acceptedAt: acceptedAt ?? this.acceptedAt,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt ?? this.completedAt,
  );
}

// ─── Mock ride requests ───────────────────────────────────
class MockScooterRequests {
  static List<ScooterTripEntity> get requests {
    final now = DateTime.now();
    return [
      ScooterTripEntity(
        id: 'sc_req_001', passengerId: 'pass_010',
        passengerName: 'Youssef Ahmed',
        pickupAddress: 'Zamalek, Cairo',
        destinationAddress: 'Tahrir Square',
        pickupLat: 30.0626, pickupLng: 31.2197,
        destLat: 30.0444, destLng: 31.2357,
        estimatedFare: 35.0, distanceKm: 3.2, durationMin: 12,
        createdAt: now.subtract(const Duration(minutes: 1)),
      ),
      ScooterTripEntity(
        id: 'sc_req_002', passengerId: 'pass_011',
        passengerName: 'Mona Samir',
        pickupAddress: 'Dokki, Giza',
        destinationAddress: 'Cairo University',
        pickupLat: 30.0360, pickupLng: 31.2127,
        destLat: 30.0261, destLng: 31.2089,
        estimatedFare: 25.0, distanceKm: 2.1, durationMin: 8,
        createdAt: now.subtract(const Duration(minutes: 3)),
      ),
      ScooterTripEntity(
        id: 'sc_req_003', passengerId: 'pass_012',
        passengerName: 'Karim Hassan',
        pickupAddress: 'Maadi Metro Station',
        destinationAddress: 'Maadi Grand Mall',
        pickupLat: 29.9602, pickupLng: 31.2569,
        destLat: 29.9650, destLng: 31.2700,
        estimatedFare: 20.0, distanceKm: 1.5, durationMin: 6,
        createdAt: now.subtract(const Duration(minutes: 5)),
      ),
    ];
  }
}
