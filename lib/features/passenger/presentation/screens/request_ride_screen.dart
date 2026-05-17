import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/router/app_router.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/features/trip/domain/entities/trip_entity.dart';
import 'package:share_drive/features/trip/presentation/providers/trip_provider.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

// ─── Mock location data ────────────────────────────────
const _kLocations = [
  {'name': 'Nasr City, Cairo',         'lat': 30.0626, 'lng': 31.3419},
  {'name': 'Heliopolis, Cairo',         'lat': 30.0920, 'lng': 31.3203},
  {'name': 'Zamalek, Cairo',            'lat': 30.0626, 'lng': 31.2197},
  {'name': 'Maadi, Cairo',              'lat': 29.9602, 'lng': 31.2569},
  {'name': 'Downtown Cairo',            'lat': 30.0444, 'lng': 31.2357},
  {'name': 'Dokki, Giza',               'lat': 30.0360, 'lng': 31.2127},
  {'name': 'New Cairo',                 'lat': 30.0311, 'lng': 31.4724},
  {'name': 'Cairo International Airport','lat': 30.1219, 'lng': 31.4056},
  {'name': 'October City',              'lat': 29.9460, 'lng': 30.9128},
  {'name': '6th of October City',       'lat': 29.9460, 'lng': 30.9128},
];

class RequestRideScreen extends ConsumerStatefulWidget {
  const RequestRideScreen({super.key});

  @override
  ConsumerState<RequestRideScreen> createState() => _RequestRideScreenState();
}

class _RequestRideScreenState extends ConsumerState<RequestRideScreen> {
  Map<String, dynamic>? _pickup;
  Map<String, dynamic>? _destination;
  bool _requesting = false;

  // ── Fare estimate logic ────────────────────────────
  double get _distanceKm {
    if (_pickup == null || _destination == null) return 0;
    final dlat = (_pickup!['lat'] as double) - (_destination!['lat'] as double);
    final dlng = (_pickup!['lng'] as double) - (_destination!['lng'] as double);
    return (dlat.abs() + dlng.abs()) * 111; // rough km approximation
  }

  double get _estimatedFare => (_distanceKm * 8).clamp(20, 400); // 8 EGP/km
  int get _estimatedMin => (_distanceKm * 2.5).round().clamp(5, 120);

  bool get _canRequest => _pickup != null && _destination != null;

  // ── Submit ride request ────────────────────────────
  Future<void> _request() async {
    setState(() => _requesting = true);
    await Future.delayed(const Duration(milliseconds: 600)); // mock

    final user = ref.read(currentUserProvider)!;
    ref.read(tripProvider.notifier).requestTrip(
      passengerId: user.uid,
      passengerName: user.name,
      pickupAddress: _pickup!['name'] as String,
      destinationAddress: _destination!['name'] as String,
      pickupLatLng: LatLng(
        _pickup!['lat'] as double,
        _pickup!['lng'] as double,
      ),
      destinationLatLng: LatLng(
        _destination!['lat'] as double,
        _destination!['lng'] as double,
      ),
      estimatedFare: _estimatedFare,
      estimatedDistanceKm: _distanceKm,
      estimatedDurationMin: _estimatedMin,
    );

    if (!mounted) return;
    context.go(AppRoutes.waitingForDriver);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Request a Ride')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Pickup ─────────────────────────
                  Text('Pickup Location', style: AppTextStyles.headingSmall),
                  const SizedBox(height: 10),
                  _LocationPicker(
                    hint: 'Select pickup point',
                    selected: _pickup,
                    dotColor: AppColors.mapPickup,
                    onSelect: (loc) => setState(() => _pickup = loc),
                  ),
                  const SizedBox(height: 20),

                  // ── Destination ────────────────────
                  Text('Destination', style: AppTextStyles.headingSmall),
                  const SizedBox(height: 10),
                  _LocationPicker(
                    hint: 'Where are you going?',
                    selected: _destination,
                    dotColor: AppColors.mapDestination,
                    onSelect: (loc) => setState(() => _destination = loc),
                  ),

                  // ── Route line visual ──────────────
                  if (_pickup != null && _destination != null) ...[
                    const SizedBox(height: 24),
                    _RoutePreview(
                      pickup: _pickup!['name'] as String,
                      destination: _destination!['name'] as String,
                      distanceKm: _distanceKm,
                      durationMin: _estimatedMin,
                    ),
                  ],
                ],
              ),
            ),
          ),

          // ── Fare + CTA ─────────────────────────────
          if (_canRequest)
            _FareBottomBar(
              fare: _estimatedFare,
              isLoading: _requesting,
              onConfirm: _requesting ? null : _request,
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _LocationPicker extends StatelessWidget {
  final String hint;
  final Map<String, dynamic>? selected;
  final Color dotColor;
  final ValueChanged<Map<String, dynamic>> onSelect;

  const _LocationPicker({
    required this.hint,
    required this.selected,
    required this.dotColor,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final result = await showModalBottomSheet<Map<String, dynamic>>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => _LocationBottomSheet(dotColor: dotColor),
        );
        if (result != null) onSelect(result);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected != null ? dotColor.withOpacity(0.5) : AppColors.border,
            width: selected != null ? 1.5 : 1,
          ),
          boxShadow: const [
            BoxShadow(color: AppColors.cardShadow, blurRadius: 6)
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                selected != null ? selected!['name'] as String : hint,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: selected != null
                      ? AppColors.textPrimary
                      : AppColors.textHint,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _LocationBottomSheet extends StatefulWidget {
  final Color dotColor;
  const _LocationBottomSheet({required this.dotColor});

  @override
  State<_LocationBottomSheet> createState() => _LocationBottomSheetState();
}

class _LocationBottomSheetState extends State<_LocationBottomSheet> {
  String _query = '';

  List<Map<String, dynamic>> get _filtered => _kLocations
      .where((l) =>
          (l['name'] as String).toLowerCase().contains(_query.toLowerCase()))
      .toList();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(width: 36, height: 4,
                decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search location...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                controller: ctrl,
                itemCount: _filtered.length,
                itemBuilder: (_, i) {
                  final loc = _filtered[i];
                  return ListTile(
                    leading: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: widget.dotColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.location_on_outlined,
                          color: widget.dotColor, size: 18),
                    ),
                    title: Text(loc['name'] as String,
                        style: AppTextStyles.bodyMedium),
                    onTap: () => Navigator.pop(context, loc),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _RoutePreview extends StatelessWidget {
  final String pickup;
  final String destination;
  final double distanceKm;
  final int durationMin;

  const _RoutePreview({
    required this.pickup,
    required this.destination,
    required this.distanceKm,
    required this.durationMin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Column(
                children: [
                  const CircleAvatar(radius: 5, backgroundColor: AppColors.mapPickup),
                  Container(width: 2, height: 30, color: AppColors.divider),
                  const CircleAvatar(radius: 5, backgroundColor: AppColors.mapDestination),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pickup, style: AppTextStyles.bodyMedium,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 16),
                    Text(destination, style: AppTextStyles.bodyMedium,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Stat(icon: Icons.route_outlined,
                  label: '${distanceKm.toStringAsFixed(1)} km'),
              _Stat(icon: Icons.access_time_rounded,
                  label: '$durationMin min'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Stat({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.bodySmall
            .copyWith(color: AppColors.textSecondary)),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
class _FareBottomBar extends StatelessWidget {
  final double fare;
  final bool isLoading;
  final VoidCallback? onConfirm;

  const _FareBottomBar({
    required this.fare,
    required this.isLoading,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [BoxShadow(color: AppColors.cardShadow, blurRadius: 16)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Estimated Fare',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary)),
                  Text(
                    '${fare.toStringAsFixed(0)} EGP',
                    style: AppTextStyles.headingLarge
                        .copyWith(color: AppColors.primary),
                  ),
                ],
              ),
              const StatusChip(
                label: 'Cash payment',
                color: AppColors.success,
                icon: Icons.payments_outlined,
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppButton(
            label: 'Confirm Ride',
            onPressed: onConfirm,
            isLoading: isLoading,
            icon: Icons.check_rounded,
          ),
        ],
      ),
    );
  }
}
