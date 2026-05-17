import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/features/transport/bus/presentation/providers/bus_provider.dart';
import 'package:share_drive/features/transport/bus/domain/entities/bus_entity.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

const _busColor = Color(0xFF6C5CE7);

class BusHomeScreen extends ConsumerWidget {
  const BusHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routes    = ref.watch(busRoutesProvider);
    final selected  = ref.watch(selectedRouteIdProvider);
    final departures = ref.watch(filteredDeparturesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('🚌 Bus')),
      body: Column(
        children: [
          // ── Route filter chips ──────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                _RouteChip(
                  label: 'All Routes',
                  selected: selected == null,
                  color: _busColor,
                  onTap: () => ref.read(selectedRouteIdProvider.notifier).state = null,
                ),
                const SizedBox(width: 8),
                ...routes.map((r) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _RouteChip(
                    label: r.routeNumber,
                    selected: selected == r.id,
                    color: _busColor,
                    onTap: () => ref.read(selectedRouteIdProvider.notifier).state = r.id,
                  ),
                )),
              ],
            ),
          ),

          // ── Departures list ─────────────────────────
          Expanded(
            child: departures.isEmpty
                ? const EmptyState(
                    icon: Icons.directions_bus_outlined,
                    title: 'No departures found',
                    subtitle: 'Try a different route filter',
                  )
                : RefreshIndicator(
                    color: _busColor,
                    onRefresh: () async {
                      await Future.delayed(const Duration(milliseconds: 600));
                      ref.read(busDeparturesProvider.notifier).refresh();
                    },
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: departures.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _DepartureCard(
                        departure: departures[i],
                        onBook: () => _book(context, ref, departures[i]),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _book(BuildContext context, WidgetRef ref, BusDeparture dep) {
    if (!dep.hasSeats) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _BookSheet(
        departure: dep,
        onConfirm: () {
          ref.read(busDeparturesProvider.notifier).bookSeat(dep.id);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Seat booked on route ${dep.routeNumber}!'),
              backgroundColor: _busColor,
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _RouteChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _RouteChip({required this.label, required this.selected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? color : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? color : AppColors.border),
        ),
        child: Text(label,
            style: AppTextStyles.labelMedium.copyWith(
                color: selected ? Colors.white : AppColors.textSecondary)),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _DepartureCard extends StatelessWidget {
  final BusDeparture departure;
  final VoidCallback onBook;
  const _DepartureCard({required this.departure, required this.onBook});

  @override
  Widget build(BuildContext context) {
    final low = departure.availableSeats <= 5;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _busColor.withOpacity(0.06),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _busColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(departure.routeNumber,
                      style: AppTextStyles.labelMedium.copyWith(color: Colors.white)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(departure.routeName,
                      style: AppTextStyles.bodyMedium,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                StatusChip(
                  label: departure.departureLabel,
                  color: low ? AppColors.warning : _busColor,
                  icon: Icons.access_time_rounded,
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _Info(Icons.route_outlined, '${departure.durationMin} min'),
                const SizedBox(width: 16),
                _Info(
                  Icons.event_seat_outlined,
                  '${departure.availableSeats} seats',
                  color: low ? AppColors.warning : null,
                ),
                const Spacer(),
                Text('${departure.fare.toStringAsFixed(0)} EGP',
                    style: AppTextStyles.headingSmall.copyWith(color: _busColor)),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: departure.hasSeats ? onBook : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _busColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    minimumSize: Size.zero,
                    elevation: 0,
                  ),
                  child: Text(departure.hasSeats ? 'Book' : 'Full',
                      style: AppTextStyles.labelMedium),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  const _Info(this.icon, this.label, {this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: color ?? AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.bodySmall.copyWith(color: color ?? AppColors.textSecondary)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
class _BookSheet extends StatelessWidget {
  final BusDeparture departure;
  final VoidCallback onConfirm;
  const _BookSheet({required this.departure, required this.onConfirm});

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
              decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Text('Confirm Booking', style: AppTextStyles.headingMedium),
          const SizedBox(height: 16),
          _Row('Route', departure.routeName),
          const Divider(height: 20),
          _Row('Departure', departure.departureLabel),
          const Divider(height: 20),
          _Row('Duration', '${departure.durationMin} min'),
          const Divider(height: 20),
          _Row('Fare', '${departure.fare.toStringAsFixed(0)} EGP'),
          const SizedBox(height: 28),
          AppButton(label: 'Confirm & Book', color: _busColor, onPressed: onConfirm),
          const SizedBox(height: 8),
          AppButton(label: 'Cancel', outlined: true, onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String l, v;
  const _Row(this.l, this.v);
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(l, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary)),
      Text(v, style: AppTextStyles.bodyMedium),
    ],
  );
}
