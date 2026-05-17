import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/features/auth/domain/entities/app_user.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  UserRole? _selected;
  bool _loading = false;

  Future<void> _confirm() async {
    if (_selected == null) return;
    setState(() => _loading = true);
    await ref.read(authProvider.notifier).setRole(_selected!);
    // Router redirect takes over → goes to /kyc
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              Text('How will you\nuse Share Drive?',
                  style: AppTextStyles.displayMedium.copyWith(height: 1.2)),
              const SizedBox(height: 8),
              Text('Choose your role. You can change this later.',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 48),

              // ── Role Cards ────────────────────────────
              _RoleCard(
                role: UserRole.passenger,
                selected: _selected == UserRole.passenger,
                onTap: () => setState(() => _selected = UserRole.passenger),
              ),
              const SizedBox(height: 16),
              _RoleCard(
                role: UserRole.driver,
                selected: _selected == UserRole.driver,
                onTap: () => setState(() => _selected = UserRole.driver),
              ),

              const Spacer(),

              AppButton(
                label: 'Continue',
                onPressed: _selected != null && !_loading ? _confirm : null,
                isLoading: _loading,
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'You can always switch roles from your profile',
                  style: AppTextStyles.captionText,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _RoleCard extends StatelessWidget {
  final UserRole role;
  final bool selected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.role,
    required this.selected,
    required this.onTap,
  });

  bool get isDriver => role == UserRole.driver;

  String get title => isDriver ? 'Driver' : 'Passenger';
  String get subtitle => isDriver
      ? 'Accept ride requests and earn money on your own schedule'
      : 'Book rides instantly and travel with ease';
  IconData get icon =>
      isDriver ? Icons.drive_eta_rounded : Icons.person_rounded;
  Color get color => isDriver ? AppColors.driverColor : AppColors.passengerColor;

  List<String> get perks => isDriver
      ? ['Set your own schedule', 'Earn per trip', 'Track your earnings']
      : ['Book in seconds', 'Live driver tracking', 'Rate your trip'];

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.06) : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? color : AppColors.border,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [BoxShadow(color: color.withOpacity(0.15), blurRadius: 16, offset: const Offset(0, 4))]
              : [const BoxShadow(color: AppColors.cardShadow, blurRadius: 8, offset: Offset(0, 2))],
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title, style: AppTextStyles.headingMedium),
                      const Spacer(),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: selected ? color : Colors.transparent,
                          border: Border.all(
                            color: selected ? color : AppColors.border,
                            width: 2,
                          ),
                        ),
                        child: selected
                            ? const Icon(Icons.check, size: 14, color: Colors.white)
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: perks
                        .map((p) => _PerkTag(label: p, color: color))
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PerkTag extends StatelessWidget {
  final String label;
  final Color color;
  const _PerkTag({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: AppTextStyles.labelSmall.copyWith(color: color)),
    );
  }
}
