import 'package:share_drive/features/transport/shared/entities/transport_entities.dart';

// ─────────────────────────────────────────────────────────
// Bus Route
// ─────────────────────────────────────────────────────────
class BusRoute {
  final String id;
  final String routeNumber;   // e.g. "72B"
  final String name;          // e.g. "Nasr City → Downtown"
  final List<BusStop> stops;
  final double baseFare;      // EGP
  final String color;         // hex for line color on map
  final bool isActive;

  const BusRoute({
    required this.id,
    required this.routeNumber,
    required this.name,
    required this.stops,
    required this.baseFare,
    required this.color,
    this.isActive = true,
  });
}

// ─────────────────────────────────────────────────────────
// Bus Stop
// ─────────────────────────────────────────────────────────
class BusStop {
  final String id;
  final String name;
  final TransportLatLng latLng;
  final int stopIndex;

  const BusStop({
    required this.id,
    required this.name,
    required this.latLng,
    required this.stopIndex,
  });
}

// ─────────────────────────────────────────────────────────
// Bus Schedule (departure times per route)
// ─────────────────────────────────────────────────────────
class BusDeparture {
  final String id;
  final String routeId;
  final String routeNumber;
  final String routeName;
  final BusStop fromStop;
  final BusStop toStop;
  final DateTime departureTime;
  final DateTime arrivalTime;
  final int availableSeats;
  final double fare;
  final BookingStatus status;

  const BusDeparture({
    required this.id,
    required this.routeId,
    required this.routeNumber,
    required this.routeName,
    required this.fromStop,
    required this.toStop,
    required this.departureTime,
    required this.arrivalTime,
    required this.availableSeats,
    required this.fare,
    this.status = BookingStatus.upcoming,
  });

  int get durationMin => arrivalTime.difference(departureTime).inMinutes;
  bool get hasSeats => availableSeats > 0;

  String get departureLabel {
    final now = DateTime.now();
    final diff = departureTime.difference(now);
    if (diff.inMinutes < 1) return 'Departing now';
    if (diff.inMinutes < 60) return 'in ${diff.inMinutes} min';
    return '${departureTime.hour.toString().padLeft(2, '0')}:'
        '${departureTime.minute.toString().padLeft(2, '0')}';
  }
}

// ─────────────────────────────────────────────────────────
// Mock data
// ─────────────────────────────────────────────────────────
class MockBusData {
  static final List<BusStop> _nasrCityStops = [
    const BusStop(id: 'bs1', name: 'Nasr City – City Stars', latLng: TransportLatLng(30.0730, 31.3480), stopIndex: 0),
    const BusStop(id: 'bs2', name: 'Abbaseya Square',         latLng: TransportLatLng(30.0720, 31.2900), stopIndex: 1),
    const BusStop(id: 'bs3', name: 'Ramses Station',           latLng: TransportLatLng(30.0626, 31.2490), stopIndex: 2),
    const BusStop(id: 'bs4', name: 'Downtown – Tahrir',        latLng: TransportLatLng(30.0444, 31.2357), stopIndex: 3),
  ];

  static final List<BusStop> _maadiStops = [
    const BusStop(id: 'bm1', name: 'Maadi Metro Station',  latLng: TransportLatLng(29.9602, 31.2569), stopIndex: 0),
    const BusStop(id: 'bm2', name: 'Zahraa Maadi',         latLng: TransportLatLng(29.9700, 31.2700), stopIndex: 1),
    const BusStop(id: 'bm3', name: 'Corniche El Nil',      latLng: TransportLatLng(30.0100, 31.2300), stopIndex: 2),
    const BusStop(id: 'bm4', name: 'Garden City',          latLng: TransportLatLng(30.0370, 31.2270), stopIndex: 3),
  ];

  static List<BusRoute> get routes => [
    BusRoute(
      id: 'br1', routeNumber: '72B',
      name: 'Nasr City → Downtown',
      stops: _nasrCityStops, baseFare: 8.0, color: '#0052D4',
    ),
    BusRoute(
      id: 'br2', routeNumber: '55A',
      name: 'Maadi → Garden City',
      stops: _maadiStops, baseFare: 6.0, color: '#00B894',
    ),
  ];

  static List<BusDeparture> get departures {
    final now = DateTime.now();
    return [
      BusDeparture(
        id: 'bd1', routeId: 'br1', routeNumber: '72B',
        routeName: 'Nasr City → Downtown',
        fromStop: _nasrCityStops.first, toStop: _nasrCityStops.last,
        departureTime: now.add(const Duration(minutes: 5)),
        arrivalTime: now.add(const Duration(minutes: 35)),
        availableSeats: 12, fare: 8.0,
      ),
      BusDeparture(
        id: 'bd2', routeId: 'br1', routeNumber: '72B',
        routeName: 'Nasr City → Downtown',
        fromStop: _nasrCityStops.first, toStop: _nasrCityStops.last,
        departureTime: now.add(const Duration(minutes: 20)),
        arrivalTime: now.add(const Duration(minutes: 50)),
        availableSeats: 24, fare: 8.0,
      ),
      BusDeparture(
        id: 'bd3', routeId: 'br2', routeNumber: '55A',
        routeName: 'Maadi → Garden City',
        fromStop: _maadiStops.first, toStop: _maadiStops.last,
        departureTime: now.add(const Duration(minutes: 8)),
        arrivalTime: now.add(const Duration(minutes: 28)),
        availableSeats: 5, fare: 6.0,
      ),
      BusDeparture(
        id: 'bd4', routeId: 'br2', routeNumber: '55A',
        routeName: 'Maadi → Garden City',
        fromStop: _maadiStops.first, toStop: _maadiStops.last,
        departureTime: now.add(const Duration(minutes: 30)),
        arrivalTime: now.add(const Duration(minutes: 50)),
        availableSeats: 30, fare: 6.0,
      ),
    ];
  }
}
