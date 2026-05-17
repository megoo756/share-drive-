enum TripStatus {
  requested,
  accepted,
  driverArrived,
  started,
  completed,
  cancelled,
}

class LatLng {
  final double lat;
  final double lng;
  const LatLng(this.lat, this.lng);

  Map<String, dynamic> toMap() => {'lat': lat, 'lng': lng};
  factory LatLng.fromMap(Map<String, dynamic> m) =>
      LatLng((m['lat'] as num).toDouble(), (m['lng'] as num).toDouble());

  @override
  String toString() => '($lat, $lng)';
}

class TripEntity {
  final String id;
  final String passengerId;
  final String passengerName;
  final String? driverId;
  final String? driverName;
  final String? driverVehicle;
  final String? driverPlate;
  final double? driverRating;

  final String pickupAddress;
  final String destinationAddress;
  final LatLng pickupLatLng;
  final LatLng destinationLatLng;

  final double estimatedFare;
  final double? finalFare;
  final double estimatedDistanceKm;
  final int estimatedDurationMin;

  final TripStatus status;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;

  const TripEntity({
    required this.id,
    required this.passengerId,
    required this.passengerName,
    this.driverId,
    this.driverName,
    this.driverVehicle,
    this.driverPlate,
    this.driverRating,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.pickupLatLng,
    required this.destinationLatLng,
    required this.estimatedFare,
    this.finalFare,
    required this.estimatedDistanceKm,
    required this.estimatedDurationMin,
    this.status = TripStatus.requested,
    required this.createdAt,
    this.acceptedAt,
    this.startedAt,
    this.completedAt,
  });

  TripEntity copyWith({
    String? driverId,
    String? driverName,
    String? driverVehicle,
    String? driverPlate,
    double? driverRating,
    TripStatus? status,
    double? finalFare,
    DateTime? acceptedAt,
    DateTime? startedAt,
    DateTime? completedAt,
  }) {
    return TripEntity(
      id: id,
      passengerId: passengerId,
      passengerName: passengerName,
      driverId: driverId ?? this.driverId,
      driverName: driverName ?? this.driverName,
      driverVehicle: driverVehicle ?? this.driverVehicle,
      driverPlate: driverPlate ?? this.driverPlate,
      driverRating: driverRating ?? this.driverRating,
      pickupAddress: pickupAddress,
      destinationAddress: destinationAddress,
      pickupLatLng: pickupLatLng,
      destinationLatLng: destinationLatLng,
      estimatedFare: estimatedFare,
      finalFare: finalFare ?? this.finalFare,
      estimatedDistanceKm: estimatedDistanceKm,
      estimatedDurationMin: estimatedDurationMin,
      status: status ?? this.status,
      createdAt: createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  bool get isActive =>
      status == TripStatus.accepted ||
      status == TripStatus.driverArrived ||
      status == TripStatus.started;

  bool get isFinished =>
      status == TripStatus.completed || status == TripStatus.cancelled;

  String get statusLabel {
    switch (status) {
      case TripStatus.requested:    return 'Looking for driver...';
      case TripStatus.accepted:     return 'Driver is on the way';
      case TripStatus.driverArrived: return 'Driver has arrived';
      case TripStatus.started:      return 'Trip in progress';
      case TripStatus.completed:    return 'Trip completed';
      case TripStatus.cancelled:    return 'Cancelled';
    }
  }
}
