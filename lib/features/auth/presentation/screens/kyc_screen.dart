import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/features/auth/domain/entities/app_user.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

class KycScreen extends ConsumerStatefulWidget {
  const KycScreen({super.key});

  @override
  ConsumerState<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends ConsumerState<KycScreen> {
  final _formKey       = GlobalKey<FormState>();
  final _phoneCtrl     = TextEditingController();
  final _vehicleCtrl   = TextEditingController();
  final _plateCtrl     = TextEditingController();

  bool _idUploaded     = false;
  bool _licenseUploaded = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _vehicleCtrl.dispose();
    _plateCtrl.dispose();
    super.dispose();
  }

  bool get _isDriver =>
      ref.read(authProvider).user?.role == UserRole.driver;

  bool get _canSubmit {
    if (_isDriver) {
      return _idUploaded &&
          _licenseUploaded &&
          _vehicleCtrl.text.isNotEmpty &&
          _plateCtrl.text.isNotEmpty;
    }
    return _idUploaded;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authProvider.notifier).submitKyc(
      vehicleModel: _isDriver ? _vehicleCtrl.text : null,
      vehiclePlate: _isDriver ? _plateCtrl.text : null,
    );
    // Router redirect takes over once kycStatus == approved
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final isPending = user?.kycStatus == KycStatus.pending;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isDriver ? 'Driver Verification' : 'Identity Verification'),
        automaticallyImplyLeading: false,
      ),
      body: isPending ? _buildPendingView() : _buildForm(),
    );
  }

  Widget _buildPendingView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.hourglass_top_rounded,
                  size: 52, color: AppColors.warning),
            ),
            const SizedBox(height: 28),
            Text('Verification in Progress',
                style: AppTextStyles.headingLarge, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              'We are reviewing your documents.\nThis usually takes less than a minute.',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Progress indicator ───────────────────
            _StepProgress(isDriver: _isDriver),
            const SizedBox(height: 28),

            Text('Verify your identity',
                style: AppTextStyles.headingLarge),
            const SizedBox(height: 6),
            Text(
              _isDriver
                  ? 'We need a few documents to activate your driver account.'
                  : 'We need to verify your identity to keep rides safe.',
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 28),

            // ── National ID ──────────────────────────
            _DocumentCard(
              title: 'National ID',
              subtitle: 'Front and back photo',
              icon: Icons.badge_outlined,
              isUploaded: _idUploaded,
              onTap: () => setState(() => _idUploaded = !_idUploaded), // mock
            ),
            const SizedBox(height: 12),

            // ── Driver-only fields ───────────────────
            if (_isDriver) ...[
              _DocumentCard(
                title: "Driver's License",
                subtitle: 'Valid license required',
                icon: Icons.drive_eta_outlined,
                isUploaded: _licenseUploaded,
                onTap: () => setState(() => _licenseUploaded = !_licenseUploaded),
              ),
              const SizedBox(height: 24),

              Text('Vehicle Information', style: AppTextStyles.headingSmall),
              const SizedBox(height: 16),

              AppTextField(
                label: 'Vehicle Model',
                hint: 'e.g. Toyota Corolla 2021',
                prefixIcon: Icons.directions_car_outlined,
                controller: _vehicleCtrl,
                onChanged: (_) => setState(() {}),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 14),

              AppTextField(
                label: 'License Plate',
                hint: 'e.g. أ ب ج 1234',
                prefixIcon: Icons.pin_outlined,
                controller: _plateCtrl,
                onChanged: (_) => setState(() {}),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 24),
            ],

            const SizedBox(height: 12),

            // ── Info note ────────────────────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline,
                      color: AppColors.info, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your documents are encrypted and only used for verification.',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.info),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            AnimatedOpacity(
              opacity: _canSubmit ? 1.0 : 0.5,
              duration: const Duration(milliseconds: 200),
              child: AppButton(
                label: 'Submit for Verification',
                onPressed: _canSubmit ? _submit : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _DocumentCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isUploaded;
  final VoidCallback onTap;

  const _DocumentCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isUploaded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUploaded
              ? AppColors.success.withOpacity(0.06)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isUploaded ? AppColors.success : AppColors.border,
            width: isUploaded ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isUploaded
                    ? AppColors.success.withOpacity(0.12)
                    : AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isUploaded ? Icons.check_circle_rounded : icon,
                color: isUploaded ? AppColors.success : AppColors.textSecondary,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.labelLarge),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isUploaded
                    ? AppColors.success.withOpacity(0.1)
                    : AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                isUploaded ? 'Uploaded ✓' : 'Upload',
                style: AppTextStyles.labelSmall.copyWith(
                  color: isUploaded ? AppColors.success : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _StepProgress extends StatelessWidget {
  final bool isDriver;
  const _StepProgress({required this.isDriver});

  @override
  Widget build(BuildContext context) {
    final steps = isDriver
        ? ['Account', 'Role', 'Documents', 'Vehicle', 'Done']
        : ['Account', 'Role', 'Documents', 'Done'];

    return Row(
      children: steps.asMap().entries.map((e) {
        final isActive = e.key <= 2;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.primary : AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              if (e.key < steps.length - 1) const SizedBox(width: 4),
            ],
          ),
        );
      }).toList(),
    );
  }
}
