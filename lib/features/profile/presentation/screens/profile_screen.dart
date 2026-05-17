import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/router/app_router.dart';
import 'package:share_drive/core/state/auth_state.dart';
import 'package:share_drive/features/auth/domain/entities/app_user.dart';
import 'package:share_drive/shared/providers/app_providers.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user     = ref.watch(currentUserProvider);
    final appMode  = ref.watch(appModeProvider);
    final isDark   = Theme.of(context).brightness == Brightness.dark;
    final isDriver = appMode == AppMode.driver;
    final bg = isDark ? AppColorsDark.background : AppColors.background;
    final surface = isDark ? AppColorsDark.surface : Colors.white;

    if (user == null) return const SizedBox();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Profile'),
        automaticallyImplyLeading: false,
        actions: [
          // Dark mode toggle
          IconButton(
            icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: () => ref.read(themeProvider.notifier).toggle(),
            tooltip: isDark ? 'Light Mode' : 'Dark Mode',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(children: [
          // ── Header ──────────────────────────────────
          Container(
            color: surface,
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 46,
                    backgroundColor: (isDriver
                            ? AppColors.driverColor
                            : AppColors.primary)
                        .withOpacity(0.12),
                    child: Icon(
                      Icons.person_rounded,
                      size: 50,
                      color: isDriver
                          ? AppColors.driverColor
                          : AppColors.primary,
                    ),
                  ),
                  Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: surface, width: 2),
                    ),
                    child: const Icon(Icons.camera_alt_rounded,
                        color: Colors.white, size: 14),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(user.name, style: AppTextStyles.headingLarge),
              Text(
                user.phone.isNotEmpty ? user.phone : (user.email ?? ''),
                style: AppTextStyles.bodyMedium.copyWith(
                  color: isDark ? AppColorsDark.textSecondary : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),

              // Badges
              Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                StatusChip(
                  label: isDriver ? 'Driver Mode' : 'Rider Mode',
                  color: isDriver ? AppColors.driverColor : AppColors.primary,
                  icon: isDriver ? Icons.drive_eta_rounded : Icons.person_rounded,
                ),
                StatusChip(
                  label: user.kycStatus == KycStatus.approved ? 'Verified ✓' : 'Unverified',
                  color: user.kycStatus == KycStatus.approved ? AppColors.success : AppColors.warning,
                  icon: Icons.verified_user_outlined,
                ),
                if (user.authMethod == AuthMethod.google)
                  const StatusChip(label: 'Google', color: Color(0xFF4285F4), icon: Icons.login_rounded),
                if (user.authMethod == AuthMethod.phone)
                  const StatusChip(label: 'Phone Verified', color: AppColors.success, icon: Icons.phone_rounded),
              ]),
              const SizedBox(height: 16),

              // ── Mode switch ─────────────────────────
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? AppColorsDark.surfaceAlt : AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(children: [
                  _ModeTab(
                    label: '🧍 Rider',
                    selected: !isDriver,
                    color: AppColors.primary,
                    onTap: () => ref.read(appModeProvider.notifier).switchTo(AppMode.rider),
                  ),
                  _ModeTab(
                    label: '🚗 Driver',
                    selected: isDriver,
                    color: AppColors.driverColor,
                    onTap: () => ref.read(appModeProvider.notifier).switchTo(AppMode.driver),
                  ),
                ]),
              ),
            ]),
          ),

          // ── Stats ────────────────────────────────────
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isDark ? AppColorsDark.border : AppColors.border),
            ),
            child: Row(children: [
              _Stat('${user.totalTrips}',  'Trips',   Icons.directions_car_rounded),
              _StatDivider(),
              _Stat('${user.rating}⭐',   'Rating',  Icons.star_rounded),
              _StatDivider(),
              _Stat('${user.walletBalance.toStringAsFixed(0)} EGP', 'Wallet', Icons.account_balance_wallet_rounded),
            ]),
          ),

          // ── Driver vehicle ───────────────────────────
          if (user.isDriver && user.hasVehicle)
            _Section(
              title: 'Vehicle',
              isDark: isDark,
              surface: surface,
              children: [
                _InfoRow(icon: Icons.directions_car_outlined, label: 'Model', value: user.vehicleModel!, isDark: isDark),
                if (user.vehiclePlate != null)
                  _InfoRow(icon: Icons.pin_outlined, label: 'Plate', value: user.vehiclePlate!, isDark: isDark),
                if (user.vehicleColor != null)
                  _InfoRow(icon: Icons.palette_outlined, label: 'Color', value: user.vehicleColor!, isDark: isDark),
              ],
            ),

          // ── Account ──────────────────────────────────
          _Section(
            title: 'Account',
            isDark: isDark,
            surface: surface,
            children: [
              if (user.phone.isNotEmpty)
                _InfoRow(icon: Icons.phone_outlined, label: 'Phone', value: user.phone, isDark: isDark),
              if (user.email != null)
                _InfoRow(icon: Icons.email_outlined, label: 'Email', value: user.email!, isDark: isDark),
            ],
          ),

          // ── Settings ─────────────────────────────────
          _Section(
            title: 'Settings',
            isDark: isDark,
            surface: surface,
            children: [
              _ActionTile(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Wallet',
                trailing: Text(
                  '${user.walletBalance.toStringAsFixed(0)} EGP',
                  style: AppTextStyles.labelMedium.copyWith(color: AppColors.primary),
                ),
                isDark: isDark,
                onTap: () => ref.read(bottomNavIndexProvider.notifier).state = 4,
              ),
              _ActionTile(
                icon: Icons.notifications_outlined,
                label: 'Notifications',
                isDark: isDark,
                onTap: () => context.push(AppRoutes.notificationsScreen),
              ),
              _ActionTile(
                icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                label: isDark ? 'Light Mode' : 'Dark Mode',
                isDark: isDark,
                onTap: () => ref.read(themeProvider.notifier).toggle(),
              ),
              _ActionTile(
                icon: Icons.language_outlined,
                label: 'Language',
                trailing: Consumer(builder: (_, ref, __) {
                  final locale = ref.watch(localeProvider);
                  return Text(
                    locale.languageCode == 'ar' ? 'العربية' : 'English',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: isDark ? AppColorsDark.textSecondary : AppColors.textSecondary,
                    ),
                  );
                }),
                isDark: isDark,
                onTap: () => ref.read(localeProvider.notifier).toggle(),
              ),
              _ActionTile(
                icon: Icons.help_outline_rounded,
                label: 'Help & Support',
                isDark: isDark,
                onTap: () {},
              ),
            ],
          ),

          // ── Logout ───────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            child: AppButton(
              label: 'Sign Out',
              outlined: true,
              color: AppColors.error,
              icon: Icons.logout_rounded,
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: surface,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    title: const Text('Sign Out'),
                    content: const Text('Are you sure you want to sign out?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Sign Out', style: TextStyle(color: AppColors.error)),
                      ),
                    ],
                  ),
                );
                if (ok == true) await ref.read(authProvider.notifier).logout();
              },
            ),
          ),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _ModeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  const _ModeTab({required this.label, required this.selected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: selected ? Colors.white : AppColors.textSecondary,
                )),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final bool isDark;
  final Color surface;
  const _Section({required this.title, required this.children, required this.isDark, required this.surface});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: Text(title,
            style: AppTextStyles.labelLarge.copyWith(
              color: isDark ? AppColorsDark.textSecondary : AppColors.textSecondary,
            )),
      ),
      Container(
        color: surface,
        child: Column(children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i < children.length - 1)
              Divider(height: 1, indent: 56, color: isDark ? AppColorsDark.divider : AppColors.divider),
          ],
        ]),
      ),
    ]);
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final bool isDark;
  const _InfoRow({required this.icon, required this.label, required this.value, required this.isDark});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    child: Row(children: [
      Icon(icon, color: isDark ? AppColorsDark.textSecondary : AppColors.textSecondary, size: 22),
      const SizedBox(width: 16),
      Text(label, style: AppTextStyles.bodyMedium.copyWith(
        color: isDark ? AppColorsDark.textSecondary : AppColors.textSecondary,
      )),
      const Spacer(),
      Text(value, style: AppTextStyles.bodyMedium),
    ]),
  );
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool isDark;
  const _ActionTile({required this.icon, required this.label, required this.onTap, this.trailing, required this.isDark});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(children: [
        Icon(icon, color: isDark ? AppColorsDark.textSecondary : AppColors.textSecondary, size: 22),
        const SizedBox(width: 16),
        Expanded(child: Text(label, style: AppTextStyles.bodyMedium)),
        if (trailing != null) ...[trailing!, const SizedBox(width: 6)],
        Icon(Icons.chevron_right_rounded,
            color: isDark ? AppColorsDark.textHint : AppColors.textHint, size: 20),
      ]),
    ),
  );
}

class _Stat extends StatelessWidget {
  final String value, label;
  final IconData icon;
  const _Stat(this.value, this.label, this.icon);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(children: [
      Icon(icon, size: 20, color: AppColors.primary),
      const SizedBox(height: 4),
      Text(value, style: AppTextStyles.labelLarge),
      Text(label, style: AppTextStyles.captionText),
    ]),
  );
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 1, height: 40,
      color: isDark ? AppColorsDark.divider : AppColors.divider,
    );
  }
}
