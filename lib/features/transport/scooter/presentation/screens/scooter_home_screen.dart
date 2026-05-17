import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/constants/commission_config.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/core/utils/location_utils.dart';
import 'package:share_drive/features/auth/domain/entities/app_user.dart';
import 'package:share_drive/features/transport/scooter/domain/entities/scooter_entity.dart';
import 'package:share_drive/features/transport/scooter/presentation/providers/scooter_provider.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';
import 'package:share_drive/shared/widgets/map_widget.dart';

const _scooterColor = Color(0xFFFF8C42); // AppColors.accent

// ─────────────────────────────────────────────────────────
// Entry: detect role → show correct screen
// ─────────────────────────────────────────────────────────
class ScooterHomeScreen extends ConsumerWidget {
  const ScooterHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDriver = ref.watch(isDriverProvider);
    return isDriver
        ? const _ScooterDriverScreen()
        : const _ScooterPassengerScreen();
  }
}

// ═════════════════════════════════════════════════════════
// PASSENGER SCREEN
// ═════════════════════════════════════════════════════════
class _ScooterPassengerScreen extends ConsumerStatefulWidget {
  const _ScooterPassengerScreen();
  @override
  ConsumerState<_ScooterPassengerScreen> createState() =>
      _ScooterPassengerScreenState();
}

class _ScooterPassengerScreenState
    extends ConsumerState<_ScooterPassengerScreen> {
  Map<String, dynamic>? _pickup;
  Map<String, dynamic>? _destination;
  bool _requesting = false;

  // Quick locations
  static const _locations = [
    {'name': 'Zamalek, Cairo',        'lat': 30.0626, 'lng': 31.2197},
    {'name': 'Tahrir Square',          'lat': 30.0444, 'lng': 31.2357},
    {'name': 'Dokki, Giza',           'lat': 30.0360, 'lng': 31.2127},
    {'name': 'Maadi Metro Station',   'lat': 29.9602, 'lng': 31.2569},
    {'name': 'Heliopolis, Cairo',     'lat': 30.0920, 'lng': 31.3203},
    {'name': 'Nasr City, Cairo',      'lat': 30.0626, 'lng': 31.3419},
    {'name': 'New Cairo',             'lat': 30.0311, 'lng': 31.4724},
    {'name': 'Cairo University',      'lat': 30.0261, 'lng': 31.2089},
    {'name': 'City Stars Mall',       'lat': 30.0730, 'lng': 31.3480},
    {'name': 'Downtown Cairo',        'lat': 30.0444, 'lng': 31.2357},
  ];

  double get _distanceKm {
    if (_pickup == null || _destination == null) return 0;
    return LocationUtils.distanceKm(
      _pickup!['lat'] as double, _pickup!['lng'] as double,
      _destination!['lat'] as double, _destination!['lng'] as double,
    );
  }

  double get _fare => CommissionConfig.calculateScooterFare(_distanceKm);
  int get _eta => LocationUtils.etaMinutes(_distanceKm, avgSpeedKmh: 25);

  Future<void> _request() async {
    setState(() => _requesting = true);
    final user = ref.read(currentUserProvider)!;
    ref.read(scooterTripProvider.notifier).requestTrip(
      passengerId: user.uid,
      passengerName: user.name,
      pickupAddress: _pickup!['name'] as String,
      destinationAddress: _destination!['name'] as String,
      pickupLat: _pickup!['lat'] as double,
      pickupLng: _pickup!['lng'] as double,
      destLat: _destination!['lat'] as double,
      destLng: _destination!['lng'] as double,
      estimatedFare: _fare,
      distanceKm: _distanceKm,
      durationMin: _eta,
    );
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    // Show waiting screen
    _showWaitingSheet();
  }

  void _showWaitingSheet() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ScooterWaitingSheet(
        trip: ref.read(scooterTripProvider)!,
        onCancel: () {
          ref.read(scooterTripProvider.notifier).cancelTrip();
          ref.read(scooterTripProvider.notifier).clearTrip();
          Navigator.pop(context);
          setState(() => _requesting = false);
        },
        onDriverFound: () {
          Navigator.pop(context);
          _showActiveTripSheet();
        },
      ),
    );
  }

  void _showActiveTripSheet() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ScooterActiveTripSheet(
        onComplete: () {
          Navigator.pop(context);
          setState(() => _requesting = false);
          _showSummarySheet();
        },
      ),
    );
  }

  void _showSummarySheet() {
    final trip = ref.read(scooterTripProvider);
    if (trip == null) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _ScooterSummarySheet(
        trip: trip,
        onDone: () {
          ref.read(scooterTripProvider.notifier).clearTrip();
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canRequest = _pickup != null && _destination != null && !_requesting;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('🛵 Scooter Ride'),
        backgroundColor: Colors.white,
      ),
      body: Column(children: [
        // ── Map ────────────────────────────────────────────
        SizedBox(
          height: 200,
          child: MapWidget(
            theme: MapTheme.passenger,
            pickupLat: _pickup != null ? _pickup!['lat'] as double : null,
            pickupLng: _pickup != null ? _pickup!['lng'] as double : null,
            destLat: _destination != null ? _destination!['lat'] as double : null,
            destLng: _destination != null ? _destination!['lng'] as double : null,
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              // Info banner
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _scooterColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(children: [
                  const Text('🛵', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Scooter Ride', style: AppTextStyles.labelLarge),
                      Text('Quick & affordable • 1 passenger',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: AppColors.textSecondary)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 20),

              // Pickup
              Text('Pickup', style: AppTextStyles.headingSmall),
              const SizedBox(height: 8),
              _LocationSelector(
                hint: 'Select pickup point',
                selected: _pickup,
                dotColor: AppColors.mapPickup,
                locations: _locations,
                onSelect: (l) => setState(() => _pickup = l),
              ),
              const SizedBox(height: 16),

              // Destination
              Text('Destination', style: AppTextStyles.headingSmall),
              const SizedBox(height: 8),
              _LocationSelector(
                hint: 'Where are you going?',
                selected: _destination,
                dotColor: AppColors.mapDestination,
                locations: _locations,
                onSelect: (l) => setState(() => _destination = l),
              ),

              // Fare estimate
              if (_pickup != null && _destination != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text('Estimated Fare',
                            style: AppTextStyles.bodySmall
                                .copyWith(color: AppColors.textSecondary)),
                        Text('${_fare.toStringAsFixed(0)} EGP',
                            style: AppTextStyles.headingLarge
                                .copyWith(color: _scooterColor)),
                      ]),
                      StatusChip(
                          label: '~$_eta min',
                          color: AppColors.success,
                          icon: Icons.timer_outlined),
                    ]),
                    const Divider(height: 16),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                      _FareRow(Icons.route_outlined,
                          '${_distanceKm.toStringAsFixed(1)} km'),
                      const _FareRow(Icons.people_outline, '1 passenger'),
                      const _FareRow(Icons.payments_outlined, 'Cash'),
                    ]),
                  ]),
                ),
              ],
            ]),
          ),
        ),

        // CTA
        Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          color: Colors.white,
          child: AppButton(
            label: 'Request Scooter Ride',
            icon: Icons.electric_scooter_rounded,
            color: _scooterColor,
            onPressed: canRequest ? _request : null,
            isLoading: _requesting,
          ),
        ),
      ]),
    );
  }
}

// ═════════════════════════════════════════════════════════
// DRIVER SCREEN
// ═════════════════════════════════════════════════════════
class _ScooterDriverScreen extends ConsumerWidget {
  const _ScooterDriverScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requests = ref.watch(scooterRequestsProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('🛵 Scooter Requests'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(scooterRequestsProvider.notifier).refresh(),
          ),
        ],
      ),
      body: Column(children: [
        // Earnings banner
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_scooterColor, Color(0xFFFF6B1A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [
            const Text('🛵', style: TextStyle(fontSize: 32)),
            const SizedBox(width: 14),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Scooter Driver Mode',
                  style: AppTextStyles.headingSmall
                      .copyWith(color: Colors.white)),
              Text('Accept requests near you',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: Colors.white70)),
            ]),
          ]),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Text('${requests.length} nearby request${requests.length != 1 ? 's' : ''}',
                style: AppTextStyles.labelMedium
                    .copyWith(color: AppColors.textSecondary)),
          ]),
        ),
        const SizedBox(height: 8),

        Expanded(
          child: requests.isEmpty
              ? const EmptyState(
                  icon: Icons.electric_scooter_rounded,
                  title: 'No scooter requests',
                  subtitle: 'Passenger requests will appear here',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: requests.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) => _ScooterRequestCard(
                    trip: requests[i],
                    onAccept: () =>
                        _accept(context, ref, requests[i], user!),
                    onDecline: () => ref
                        .read(scooterRequestsProvider.notifier)
                        .removeRequest(requests[i].id),
                  ),
                ),
        ),
      ]),
    );
  }

  void _accept(BuildContext context, WidgetRef ref,
      ScooterTripEntity trip, AppUser driver) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _ScooterAcceptSheet(
        trip: trip,
        onConfirm: () {
          ref.read(scooterTripProvider.notifier).requestTrip(
            passengerId: trip.passengerId,
            passengerName: trip.passengerName,
            pickupAddress: trip.pickupAddress,
            destinationAddress: trip.destinationAddress,
            pickupLat: trip.pickupLat, pickupLng: trip.pickupLng,
            destLat: trip.destLat, destLng: trip.destLng,
            estimatedFare: trip.estimatedFare,
            distanceKm: trip.distanceKm, durationMin: trip.durationMin,
          );
          ref.read(scooterTripProvider.notifier).acceptTrip(
            driverId: driver.uid,
            driverName: driver.name,
            scooterModel: driver.vehicleModel ?? 'Scooter',
            plateNumber: driver.vehiclePlate ?? '—',
            driverRating: driver.rating,
          );
          ref.read(scooterRequestsProvider.notifier).removeRequest(trip.id);
          Navigator.pop(context);
          // Show active trip management
          showModalBottomSheet(
            context: context,
            isDismissible: false,
            enableDrag: false,
            backgroundColor: Colors.transparent,
            builder: (_) => _ScooterDriverTripSheet(ref: ref),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Sub-widgets
// ─────────────────────────────────────────────────────────

class _LocationSelector extends StatelessWidget {
  final String hint;
  final Map<String, dynamic>? selected;
  final Color dotColor;
  final List<Map<String, dynamic>> locations;
  final ValueChanged<Map<String, dynamic>> onSelect;

  const _LocationSelector({
    required this.hint, required this.selected, required this.dotColor,
    required this.locations, required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final result = await showModalBottomSheet<Map<String, dynamic>>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => _PickerSheet(
              locations: locations, dotColor: dotColor),
        );
        if (result != null) onSelect(result);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected != null
                ? dotColor.withOpacity(0.5)
                : AppColors.border,
            width: selected != null ? 1.5 : 1,
          ),
        ),
        child: Row(children: [
          CircleAvatar(radius: 5, backgroundColor: dotColor),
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
          const Icon(Icons.keyboard_arrow_down_rounded,
              color: AppColors.textSecondary, size: 20),
        ]),
      ),
    );
  }
}

class _PickerSheet extends StatefulWidget {
  final List<Map<String, dynamic>> locations;
  final Color dotColor;
  const _PickerSheet({required this.locations, required this.dotColor});

  @override
  State<_PickerSheet> createState() => _PickerSheetState();
}

class _PickerSheetState extends State<_PickerSheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.locations
        .where((l) =>
            (l['name'] as String).toLowerCase().contains(_q.toLowerCase()))
        .toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(children: [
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
              onChanged: (v) => setState(() => _q = v),
              decoration: InputDecoration(
                hintText: 'Search location...',
                prefixIcon: const Icon(Icons.search, size: 20),
                filled: true, fillColor: AppColors.background,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              controller: ctrl,
              itemCount: filtered.length,
              itemBuilder: (_, i) => ListTile(
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor: widget.dotColor.withOpacity(0.1),
                  child: Icon(Icons.location_on_outlined,
                      color: widget.dotColor, size: 16),
                ),
                title: Text(filtered[i]['name'] as String),
                onTap: () => Navigator.pop(context, filtered[i]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _FareRow extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FareRow(this.icon, this.label);

  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, size: 14, color: AppColors.textSecondary),
    const SizedBox(width: 4),
    Text(label,
        style: AppTextStyles.bodySmall
            .copyWith(color: AppColors.textSecondary)),
  ]);
}

// ─── Waiting Sheet ────────────────────────────────────────
class _ScooterWaitingSheet extends StatefulWidget {
  final ScooterTripEntity trip;
  final VoidCallback onCancel;
  final VoidCallback onDriverFound;

  const _ScooterWaitingSheet(
      {required this.trip,
      required this.onCancel,
      required this.onDriverFound});

  @override
  State<_ScooterWaitingSheet> createState() => _ScooterWaitingSheetState();
}

class _ScooterWaitingSheetState extends State<_ScooterWaitingSheet>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  int _secs = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000))
      ..repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _secs++);
    });
    // Mock: driver accepts after 5 seconds
    Future.delayed(const Duration(seconds: 5), () {
      if (!mounted) return;
      _timer?.cancel();
      widget.onDriverFound();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => Stack(alignment: Alignment.center, children: [
            ...List.generate(3, (i) => Transform.scale(
              scale: 1.0 + (i + 1) * 0.3 * _ctrl.value,
              child: Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _scooterColor.withOpacity(
                      (1 - _ctrl.value * 0.5) / (i + 1) * 0.3),
                ),
              ),
            )),
            Container(
              width: 80, height: 80,
              decoration: const BoxDecoration(
                  color: _scooterColor, shape: BoxShape.circle),
              child: const Icon(Icons.electric_scooter_rounded,
                  color: Colors.white, size: 36),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        Text('Finding scooter driver...', style: AppTextStyles.headingMedium),
        const SizedBox(height: 8),
        Text('${_secs}s elapsed',
            style: AppTextStyles.bodySmall
                .copyWith(color: AppColors.textHint)),
        const SizedBox(height: 8),
        Text(
          '${widget.trip.pickupAddress} → ${widget.trip.destinationAddress}',
          style: AppTextStyles.bodySmall
              .copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: AppButton(
            label: 'Cancel Request',
            outlined: true,
            color: AppColors.error,
            onPressed: widget.onCancel,
            height: 44,
          ),
        ),
      ]),
    );
  }
}

// ─── Active Trip Sheet (passenger) ───────────────────────
class _ScooterActiveTripSheet extends ConsumerStatefulWidget {
  final VoidCallback onComplete;
  const _ScooterActiveTripSheet({required this.onComplete});

  @override
  ConsumerState<_ScooterActiveTripSheet> createState() =>
      _ScooterActiveTripSheetState();
}

class _ScooterActiveTripSheetState
    extends ConsumerState<_ScooterActiveTripSheet> {
  double _progress = 0;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    // Auto-complete after 8 seconds (mock)
    _t = Timer.periodic(const Duration(milliseconds: 200), (_) {
      setState(() => _progress = (_progress + 0.02).clamp(0, 1));
      if (_progress >= 1) {
        _t?.cancel();
        ref.read(scooterTripProvider.notifier).completeTrip();
        widget.onComplete();
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trip = ref.watch(scooterTripProvider);
    if (trip == null) return const SizedBox();

    return Container(
      height: MediaQuery.of(context).size.height * 0.55,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        Container(width: 36, height: 4,
            decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 20),

        StatusChip(
            label: trip.status.label,
            color: _scooterColor,
            icon: Icons.electric_scooter_rounded),
        const SizedBox(height: 20),

        // Driver info
        if (trip.driverName != null)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: _scooterColor.withOpacity(0.12),
                child: const Icon(Icons.person,
                    color: _scooterColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(trip.driverName!,
                      style: AppTextStyles.labelLarge),
                  Text(
                    '${trip.scooterModel ?? 'Scooter'} · ${trip.plateNumber ?? ''}',
                    style: AppTextStyles.bodySmall
                        .copyWith(color: AppColors.textSecondary),
                  ),
                ]),
              ),
              Row(children: [
                const Icon(Icons.star_rounded,
                    color: Colors.amber, size: 14),
                const SizedBox(width: 4),
                Text('${trip.driverRating ?? 5.0}',
                    style: AppTextStyles.labelMedium),
              ]),
            ]),
          ),
        const SizedBox(height: 20),

        // Progress
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
          Text('Trip Progress', style: AppTextStyles.labelMedium),
          Text('${(_progress * 100).round()}%',
              style: AppTextStyles.labelMedium
                  .copyWith(color: _scooterColor)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: _progress,
            backgroundColor: AppColors.divider,
            color: _scooterColor,
            minHeight: 8,
          ),
        ),

        const Spacer(),
        Row(children: [
          const Icon(Icons.route_outlined,
              size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(
              '${trip.pickupAddress} → ${trip.destinationAddress}',
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.textSecondary),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ]),
      ]),
    );
  }
}

// ─── Trip Summary Sheet ───────────────────────────────────
class _ScooterSummarySheet extends StatelessWidget {
  final ScooterTripEntity trip;
  final VoidCallback onDone;
  const _ScooterSummarySheet({required this.trip, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 36, height: 4,
            decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 20),
        const Icon(Icons.check_circle_rounded,
            color: AppColors.success, size: 56),
        const SizedBox(height: 12),
        Text('Trip Completed!', style: AppTextStyles.headingLarge),
        const SizedBox(height: 20),
        _Row('From', trip.pickupAddress),
        const Divider(height: 16),
        _Row('To', trip.destinationAddress),
        const Divider(height: 16),
        _Row('Distance', '${trip.distanceKm.toStringAsFixed(1)} km'),
        const Divider(height: 16),
        _Row('Fare Paid',
            '${(trip.finalFare ?? trip.estimatedFare).toStringAsFixed(0)} EGP'),
        const SizedBox(height: 24),
        AppButton(
          label: 'Done',
          color: _scooterColor,
          onPressed: onDone,
        ),
      ]),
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
      Text(l,
          style: AppTextStyles.bodyMedium
              .copyWith(color: AppColors.textSecondary)),
      Flexible(
        child: Text(v,
            style: AppTextStyles.bodyMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end),
      ),
    ],
  );
}

// ─── Driver: Request Card ─────────────────────────────────
class _ScooterRequestCard extends StatelessWidget {
  final ScooterTripEntity trip;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  const _ScooterRequestCard(
      {required this.trip, required this.onAccept, required this.onDecline});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 8)
        ],
      ),
      child: Column(children: [
        // Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: _scooterColor.withOpacity(0.1),
              child: Text(
                trip.passengerName.isNotEmpty
                    ? trip.passengerName[0].toUpperCase()
                    : '?',
                style: AppTextStyles.headingSmall
                    .copyWith(color: _scooterColor),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(trip.passengerName,
                    style: AppTextStyles.labelLarge),
                Text(LocationUtils.timeAgo(trip.createdAt),
                    style: AppTextStyles.captionText),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('${trip.estimatedFare.toStringAsFixed(0)} EGP',
                  style: AppTextStyles.headingSmall
                      .copyWith(color: _scooterColor)),
              Text('Your cut: ${trip.driverPayout.toStringAsFixed(0)} EGP',
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.success)),
            ]),
          ]),
        ),
        const Divider(height: 20),

        // Route
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            Column(children: [
              const CircleAvatar(
                  radius: 4, backgroundColor: AppColors.mapPickup),
              Container(
                  width: 1.5, height: 24, color: AppColors.divider),
              const CircleAvatar(
                  radius: 4, backgroundColor: AppColors.mapDestination),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(trip.pickupAddress,
                    style: AppTextStyles.bodyMedium,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 12),
                Text(trip.destinationAddress,
                    style: AppTextStyles.bodyMedium,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
              ]),
            ),
          ]),
        ),

        // Stats + actions
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            _Chip(Icons.route_outlined,
                '${trip.distanceKm.toStringAsFixed(1)} km'),
            const SizedBox(width: 8),
            _Chip(Icons.timer_outlined, '${trip.durationMin} min'),
            const Spacer(),
            // Platform commission badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('2 EGP platform',
                  style: AppTextStyles.labelSmall
                      .copyWith(color: AppColors.info)),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: onDecline,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.background,
                foregroundColor: AppColors.textSecondary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                elevation: 0,
                minimumSize: Size.zero,
              ),
              child: const Text('Pass'),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: onAccept,
              style: ElevatedButton.styleFrom(
                backgroundColor: _scooterColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                elevation: 0,
                minimumSize: Size.zero,
              ),
              child: const Text('Accept'),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip(this.icon, this.label);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 13, color: AppColors.textSecondary),
      const SizedBox(width: 4),
      Text(label,
          style: AppTextStyles.labelSmall
              .copyWith(color: AppColors.textSecondary)),
    ]),
  );
}

// ─── Driver: Accept Confirm Sheet ────────────────────────
class _ScooterAcceptSheet extends StatelessWidget {
  final ScooterTripEntity trip;
  final VoidCallback onConfirm;
  const _ScooterAcceptSheet(
      {required this.trip, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 36, height: 4,
            decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 20),
        Text('Accept this scooter ride?',
            style: AppTextStyles.headingMedium),
        const SizedBox(height: 6),
        Text('${trip.passengerName} • ${trip.distanceKm.toStringAsFixed(1)} km',
            style: AppTextStyles.bodyMedium
                .copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(children: [
            _SRow('Fare', '${trip.estimatedFare.toStringAsFixed(0)} EGP'),
            const Divider(height: 12),
            const _SRow('Platform commission', '2 EGP'),
            const Divider(height: 12),
            _SRow('Your earnings',
                '${trip.driverPayout.toStringAsFixed(0)} EGP',
                bold: true, color: AppColors.success),
          ]),
        ),
        const SizedBox(height: 24),
        Row(children: [
          Expanded(
            child: AppButton(
              label: 'Decline', outlined: true,
              color: AppColors.textSecondary,
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppButton(
              label: 'Accept',
              color: _scooterColor,
              onPressed: onConfirm,
            ),
          ),
        ]),
      ]),
    );
  }
}

class _SRow extends StatelessWidget {
  final String l, v;
  final bool bold;
  final Color? color;
  const _SRow(this.l, this.v, {this.bold = false, this.color});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(l,
          style: AppTextStyles.bodySmall
              .copyWith(color: AppColors.textSecondary)),
      Text(v,
          style: bold
              ? AppTextStyles.labelLarge.copyWith(color: color)
              : AppTextStyles.bodySmall.copyWith(color: color)),
    ],
  );
}

// ─── Driver: Active trip management ──────────────────────
class _ScooterDriverTripSheet extends ConsumerStatefulWidget {
  final WidgetRef ref;
  const _ScooterDriverTripSheet({required this.ref});

  @override
  ConsumerState<_ScooterDriverTripSheet> createState() =>
      _ScooterDriverTripSheetState();
}

class _ScooterDriverTripSheetState
    extends ConsumerState<_ScooterDriverTripSheet> {
  @override
  Widget build(BuildContext ctx) {
    final trip = ref.watch(scooterTripProvider);
    if (trip == null) return const SizedBox();

    return Container(
      height: MediaQuery.of(ctx).size.height * 0.5,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(children: [
        Container(width: 36, height: 4,
            decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 16),
        StatusChip(label: trip.status.label,
            color: _scooterColor,
            icon: Icons.electric_scooter_rounded),
        const SizedBox(height: 16),
        Text(trip.passengerName,
            style: AppTextStyles.headingMedium),
        Text('${trip.pickupAddress} → ${trip.destinationAddress}',
            style: AppTextStyles.bodySmall
                .copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center),
        const Spacer(),
        if (trip.status == ScooterTripStatus.accepted)
          AppButton(
            label: "I've Arrived",
            color: AppColors.warning,
            icon: Icons.location_on_rounded,
            onPressed: () => ref
                .read(scooterTripProvider.notifier)
                .markArrived(),
          ),
        if (trip.status == ScooterTripStatus.driverArrived)
          AppButton(
            label: 'Start Trip',
            color: AppColors.success,
            icon: Icons.play_arrow_rounded,
            onPressed: () =>
                ref.read(scooterTripProvider.notifier).startTrip(),
          ),
        if (trip.status == ScooterTripStatus.started)
          AppButton(
            label: 'Complete Trip — ${trip.driverPayout.toStringAsFixed(0)} EGP earned',
            color: _scooterColor,
            icon: Icons.flag_rounded,
            onPressed: () {
              ref.read(scooterTripProvider.notifier).completeTrip();
              Navigator.pop(ctx);
              ref.read(scooterTripProvider.notifier).clearTrip();
            },
          ),
      ]),
    );
  }
}
