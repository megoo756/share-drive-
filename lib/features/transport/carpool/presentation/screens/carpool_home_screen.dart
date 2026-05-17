import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/features/transport/carpool/domain/entities/carpool_entity.dart';
import 'package:share_drive/features/transport/carpool/presentation/providers/carpool_provider.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

const _carpoolColor = AppColors.driverColor;

class CarpoolHomeScreen extends ConsumerStatefulWidget {
  const CarpoolHomeScreen({super.key});

  @override
  ConsumerState<CarpoolHomeScreen> createState() => _CarpoolHomeScreenState();
}

class _CarpoolHomeScreenState extends ConsumerState<CarpoolHomeScreen> {
  final _originCtrl = TextEditingController();
  final _destCtrl   = TextEditingController();

  @override
  void dispose() {
    _originCtrl.dispose();
    _destCtrl.dispose();
    super.dispose();
  }

  void _search() {
    ref.read(carpoolFilterProvider.notifier).state =
        CarpoolFilter(origin: _originCtrl.text, destination: _destCtrl.text);
    FocusScope.of(context).unfocus();
  }

  void _clear() {
    _originCtrl.clear();
    _destCtrl.clear();
    ref.read(carpoolFilterProvider.notifier).state = const CarpoolFilter();
  }

  @override
  Widget build(BuildContext context) {
    final trips = ref.watch(filteredCarpoolTripsProvider);
    final filter = ref.watch(carpoolFilterProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('🚘 Carpool')),
      body: Column(
        children: [
          // ── Search bar ──────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _originCtrl,
                        decoration: InputDecoration(
                          hintText: 'From...',
                          prefixIcon: const Icon(Icons.circle, color: AppColors.mapPickup, size: 12),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: AppColors.border)),
                          filled: true, fillColor: AppColors.background,
                        ),
                        onSubmitted: (_) => _search(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, color: AppColors.textHint),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _destCtrl,
                        decoration: InputDecoration(
                          hintText: 'To...',
                          prefixIcon: const Icon(Icons.circle, color: AppColors.mapDestination, size: 12),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: AppColors.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: AppColors.border)),
                          filled: true, fillColor: AppColors.background,
                        ),
                        onSubmitted: (_) => _search(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Search',
                        icon: Icons.search_rounded,
                        onPressed: _search,
                        height: 42,
                        color: _carpoolColor,
                      ),
                    ),
                    if (!filter.isEmpty) ...[
                      const SizedBox(width: 10),
                      AppButton(
                        label: 'Clear',
                        outlined: true,
                        color: AppColors.textSecondary,
                        onPressed: _clear,
                        height: 42,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // ── Results ─────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Row(
              children: [
                Text('${trips.length} trip${trips.length == 1 ? '' : 's'} found',
                    style: AppTextStyles.labelMedium
                        .copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),

          Expanded(
            child: trips.isEmpty
                ? const EmptyState(
                    icon: Icons.directions_car_outlined,
                    title: 'No carpool trips found',
                    subtitle: 'Try adjusting your search or check back later',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: trips.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _CarpoolCard(
                      trip: trips[i],
                      onBook: () => _showBookSheet(context, ref, trips[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _showBookSheet(BuildContext context, WidgetRef ref, CarpoolTrip trip) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _BookSheet(
        trip: trip,
        onConfirm: (seats) {
          final user = ref.read(currentUserProvider);
          if (user == null) return;
          ref.read(carpoolTripsProvider.notifier).bookSeat(
            trip.id, user.uid, user.name, seats,
          );
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$seats seat${seats > 1 ? 's' : ''} booked with ${trip.driverName}!'),
              backgroundColor: _carpoolColor,
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _CarpoolCard extends StatelessWidget {
  final CarpoolTrip trip;
  final VoidCallback onBook;
  const _CarpoolCard({required this.trip, required this.onBook});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: _carpoolColor.withOpacity(0.1),
                  child: Text(
                    trip.driverName.isNotEmpty ? trip.driverName[0] : '?',
                    style: AppTextStyles.headingSmall.copyWith(color: _carpoolColor),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trip.driverName, style: AppTextStyles.labelLarge),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.amber, size: 13),
                          const SizedBox(width: 3),
                          Text('${trip.driverRating}',
                              style: AppTextStyles.bodySmall),
                          const SizedBox(width: 8),
                          Text(trip.vehicleModel,
                              style: AppTextStyles.bodySmall
                                  .copyWith(color: AppColors.textSecondary),
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('${trip.pricePerSeat.toStringAsFixed(0)} EGP',
                        style: AppTextStyles.headingSmall
                            .copyWith(color: _carpoolColor)),
                    Text('per seat', style: AppTextStyles.captionText),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 20),

          // Route
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Column(
                  children: [
                    const CircleAvatar(radius: 4, backgroundColor: AppColors.mapPickup),
                    Container(width: 1.5, height: 24, color: AppColors.divider),
                    const CircleAvatar(radius: 4, backgroundColor: AppColors.mapDestination),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trip.originCity, style: AppTextStyles.bodyMedium),
                      const SizedBox(height: 12),
                      Text(trip.destinationCity, style: AppTextStyles.bodyMedium),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    StatusChip(
                      label: trip.departureLabel,
                      color: _carpoolColor,
                      icon: Icons.access_time_rounded,
                    ),
                    const SizedBox(height: 8),
                    StatusChip(
                      label: '${trip.availableSeats} seats left',
                      color: trip.availableSeats <= 1
                          ? AppColors.warning
                          : AppColors.success,
                      icon: Icons.event_seat_outlined,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Preferences + book
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (trip.allowLuggage) const _Pref(Icons.luggage_outlined, 'Luggage'),
                if (trip.allowPets) ...[
                  const SizedBox(width: 8),
                  const _Pref(Icons.pets_outlined, 'Pets'),
                ],
                if (!trip.smokingAllowed) ...[
                  const SizedBox(width: 8),
                  const _Pref(Icons.smoke_free_outlined, 'No Smoke'),
                ],
                const Spacer(),
                ElevatedButton(
                  onPressed: trip.hasSeats ? onBook : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _carpoolColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    elevation: 0,
                  ),
                  child: Text(trip.hasSeats ? 'Book' : 'Full'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pref extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Pref(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 3),
        Text(label, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
class _BookSheet extends StatefulWidget {
  final CarpoolTrip trip;
  final void Function(int seats) onConfirm;
  const _BookSheet({required this.trip, required this.onConfirm});

  @override
  State<_BookSheet> createState() => _BookSheetState();
}

class _BookSheetState extends State<_BookSheet> {
  int _seats = 1;

  @override
  Widget build(BuildContext context) {
    final total = widget.trip.pricePerSeat * _seats;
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
          Text('Book Carpool Seat', style: AppTextStyles.headingMedium),
          const SizedBox(height: 20),

          // Trip summary
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _InfoRow('Route', '${widget.trip.originCity} → ${widget.trip.destinationCity}'),
                const SizedBox(height: 6),
                _InfoRow('Driver', widget.trip.driverName),
                const SizedBox(height: 6),
                _InfoRow('Departure', widget.trip.departureLabel),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Seat selector
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Number of Seats', style: AppTextStyles.bodyMedium),
              Row(
                children: [
                  _SeatBtn(Icons.remove_rounded, () {
                    if (_seats > 1) setState(() => _seats--);
                  }),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('$_seats', style: AppTextStyles.headingMedium),
                  ),
                  _SeatBtn(Icons.add_rounded, () {
                    if (_seats < widget.trip.availableSeats) setState(() => _seats++);
                  }),
                ],
              ),
            ],
          ),
          const Divider(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total', style: AppTextStyles.headingSmall),
              Text('${total.toStringAsFixed(0)} EGP',
                  style: AppTextStyles.headingSmall.copyWith(color: _carpoolColor)),
            ],
          ),
          const SizedBox(height: 24),

          AppButton(
            label: 'Confirm Booking',
            color: _carpoolColor,
            onPressed: () => widget.onConfirm(_seats),
          ),
          const SizedBox(height: 8),
          AppButton(
            label: 'Cancel', outlined: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String l, v;
  const _InfoRow(this.l, this.v);
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(l, style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary)),
      Text(v, style: AppTextStyles.bodySmall),
    ],
  );
}

class _SeatBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _SeatBtn(this.icon, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 32, height: 32,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Icon(icon, size: 16),
    ),
  );
}
