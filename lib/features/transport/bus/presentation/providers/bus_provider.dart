import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_drive/features/transport/bus/domain/entities/bus_entity.dart';

// ─── Departures list ──────────────────────────────────────
final busDeparturesProvider = StateNotifierProvider<BusDeparturesNotifier, List<BusDeparture>>(
  (ref) => BusDeparturesNotifier(),
);

class BusDeparturesNotifier extends StateNotifier<List<BusDeparture>> {
  BusDeparturesNotifier() : super(MockBusData.departures);

  void refresh() => state = MockBusData.departures;

  void bookSeat(String departureId) {
    state = state.map((d) {
      if (d.id == departureId && d.availableSeats > 0) {
        return BusDeparture(
          id: d.id, routeId: d.routeId,
          routeNumber: d.routeNumber, routeName: d.routeName,
          fromStop: d.fromStop, toStop: d.toStop,
          departureTime: d.departureTime, arrivalTime: d.arrivalTime,
          availableSeats: d.availableSeats - 1,
          fare: d.fare, status: d.status,
        );
      }
      return d;
    }).toList();
  }
}

// ─── Routes list ─────────────────────────────────────────
final busRoutesProvider = Provider<List<BusRoute>>(
  (_) => MockBusData.routes,
);

// ─── Selected route filter ────────────────────────────────
final selectedRouteIdProvider = StateProvider<String?>((ref) => null);

final filteredDeparturesProvider = Provider<List<BusDeparture>>((ref) {
  final all = ref.watch(busDeparturesProvider);
  final routeId = ref.watch(selectedRouteIdProvider);
  if (routeId == null) return all;
  return all.where((d) => d.routeId == routeId).toList();
});
