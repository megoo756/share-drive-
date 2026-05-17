import 'package:share_drive/features/transport/shared/entities/transport_entities.dart';

// Car ride = the standard on-demand ride (same as TripEntity but scoped to transport feature)
// This entity is for the booking history / fare display layer
class CarRideEntity {
  final String id;
  final String passengerId;
  final String? driverName;
  final String? driverVehicle;
  final String? driverPlate;
  final double? driverRating;

  final String pickupAddress;
  final String destinationAddress;
  final TransportLatLng pickupLatLng;
  final TransportLatLng destinationLatLng;

  final double fare;
  final double distanceKm;
  final int durationMin;

  final BookingStatus status;
  final DateTime bookedAt;

  const CarRideEntity({
    required this.id,
    required this.passengerId,
    this.driverName,
    this.driverVehicle,
    this.driverPlate,
    this.driverRating,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.pickupLatLng,
    required this.destinationLatLng,
    required this.fare,
    required this.distanceKm,
    required this.durationMin,
    this.status = BookingStatus.upcoming,
    required this.bookedAt,
  });
}

// Fare tiers for car rides
class CarFareTier {
  final String name;       // Economy / Comfort / XL
  final String icon;       // emoji
  final double multiplier; // 1.0 / 1.4 / 1.8
  final int seatsAvailable;
  final String eta;        // "3 min"

  const CarFareTier({
    required this.name,
    required this.icon,
    required this.multiplier,
    required this.seatsAvailable,
    required this.eta,
  });

  static const List<CarFareTier> all = [
    CarFareTier(name: 'Economy',  icon: '🚗', multiplier: 1.0, seatsAvailable: 3, eta: '3 min'),
    CarFareTier(name: 'Comfort',  icon: '🚙', multiplier: 1.4, seatsAvailable: 3, eta: '5 min'),
    CarFareTier(name: 'XL',       icon: '🚐', multiplier: 1.8, seatsAvailable: 6, eta: '7 min'),
  ];
}
