import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/router/app_router.dart';
import 'package:share_drive/features/trip/presentation/providers/trip_provider.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

class RatingScreen extends ConsumerStatefulWidget {
  final String tripId;
  const RatingScreen({super.key, required this.tripId});

  @override
  ConsumerState<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends ConsumerState<RatingScreen> {
  int _stars = 0;
  final Set<String> _tags = {};
  final _ctrl = TextEditingController();
  bool _submitted = false;

  static const _positiveTags = ['Friendly', 'On time', 'Safe driver', 'Clean car', 'Great route'];
  static const _negativeTags = ['Late', 'Rude', 'Unsafe driving', 'Dirty car', 'Wrong route'];

  List<String> get _activeTags => _stars >= 4 ? _positiveTags : _negativeTags;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _submitted = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      ref.read(tripProvider.notifier).clearTrip();
      context.go(AppRoutes.passengerHome);
    });
  }

  @override
  Widget build(BuildContext context) {
    final trip = ref.watch(tripProvider);

    if (_submitted) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 500),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: const Icon(Icons.favorite_rounded,
                    color: AppColors.error, size: 80),
              ),
              const SizedBox(height: 24),
              Text('Thanks for rating!', style: AppTextStyles.headingLarge),
              const SizedBox(height: 8),
              Text('Your feedback helps us improve.',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Rate Your Ride'), automaticallyImplyLeading: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),

            // Driver avatar
            CircleAvatar(
              radius: 44,
              backgroundColor: AppColors.driverColor.withOpacity(0.12),
              child: const Icon(Icons.person, color: AppColors.driverColor, size: 44),
            ),
            const SizedBox(height: 14),
            Text(trip?.driverName ?? 'Your Driver',
                style: AppTextStyles.headingMedium),
            Text(trip?.driverVehicle ?? '',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 32),

            Text('How was your trip?', style: AppTextStyles.headingSmall),
            const SizedBox(height: 20),

            // Stars
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                final filled = i < _stars;
                return GestureDetector(
                  onTap: () => setState(() {
                    _stars = i + 1;
                    _tags.clear();
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      filled ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: filled ? Colors.amber : AppColors.textHint,
                      size: filled ? 46 : 40,
                    ),
                  ),
                );
              }),
            ),

            if (_stars > 0) ...[
              const SizedBox(height: 8),
              Text(_ratingLabel, style: AppTextStyles.labelLarge
                  .copyWith(color: _stars >= 4 ? AppColors.success : AppColors.warning)),
              const SizedBox(height: 28),

              // Tags
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: _activeTags.map((tag) {
                  final selected = _tags.contains(tag);
                  return GestureDetector(
                    onTap: () => setState(() {
                      selected ? _tags.remove(tag) : _tags.add(tag);
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary.withOpacity(0.1)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: selected ? AppColors.primary : AppColors.border,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Text(tag,
                          style: AppTextStyles.labelMedium.copyWith(
                            color: selected ? AppColors.primary : AppColors.textSecondary,
                          )),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Comment
              AppTextField(
                label: 'Add a comment (optional)',
                hint: 'Tell us more about your experience...',
                controller: _ctrl,
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              AppButton(
                label: 'Submit Rating',
                icon: Icons.send_rounded,
                onPressed: _submit,
              ),
            ],

            if (_stars == 0) ...[
              const SizedBox(height: 48),
              Text('Tap a star to rate', style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textHint)),
            ],

            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                ref.read(tripProvider.notifier).clearTrip();
                context.go(AppRoutes.passengerHome);
              },
              child: const Text('Skip'),
            ),
          ],
        ),
      ),
    );
  }

  String get _ratingLabel {
    switch (_stars) {
      case 1: return 'Poor';
      case 2: return 'Fair';
      case 3: return 'Good';
      case 4: return 'Very Good';
      case 5: return 'Excellent!';
      default: return '';
    }
  }
}
