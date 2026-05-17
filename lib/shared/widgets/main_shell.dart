import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/shared/providers/app_providers.dart';
import 'package:share_drive/features/home/presentation/screens/home_screen.dart';
import 'package:share_drive/features/transport/presentation/drive_screen.dart';
import 'package:share_drive/features/transport/scooter/presentation/screens/scooter_home_screen.dart';
import 'package:share_drive/features/market/presentation/screens/market_screen.dart';
import 'package:share_drive/features/wallet/presentation/screens/wallet_screen.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  static const _tabs = [
    _TabItem(icon: Icons.home_rounded,             label: 'Home'),
    _TabItem(icon: Icons.directions_car_rounded,   label: 'Drive'),
    _TabItem(icon: Icons.electric_scooter_rounded, label: 'Scooter'),
    _TabItem(icon: Icons.storefront_rounded,       label: 'Market'),
    _TabItem(icon: Icons.account_balance_wallet_rounded, label: 'Wallet'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idx     = ref.watch(bottomNavIndexProvider);
    final isDriver = ref.watch(isDriverModeProvider);
    final isDark  = Theme.of(context).brightness == Brightness.dark;

    final screens = [
      const HomeScreen(),
      const DriveScreen(),
      const ScooterHomeScreen(),
      const MarketScreen(),
      const WalletScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: idx,
        children: screens,
      ),

      // ── Bottom Navigation ─────────────────────────────
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColorsDark.surface : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.4 : 0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: List.generate(_tabs.length, (i) {
                final selected = idx == i;
                final color = isDriver
                    ? (isDark ? AppColorsDark.driverColor : AppColors.driverColor)
                    : (isDark ? AppColorsDark.primary : AppColors.primary);
                return Expanded(
                  child: GestureDetector(
                    onTap: () => ref
                        .read(bottomNavIndexProvider.notifier)
                        .state = i,
                    behavior: HitTestBehavior.opaque,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeInOut,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? color.withOpacity(0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedScale(
                            scale: selected ? 1.2 : 1.0,
                            duration: const Duration(milliseconds: 200),
                            child: Icon(
                              _tabs[i].icon,
                              size: 22,
                              color: selected
                                  ? color
                                  : (isDark
                                      ? AppColorsDark.textHint
                                      : AppColors.textHint),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _tabs[i].label,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: selected
                                  ? color
                                  : (isDark
                                      ? AppColorsDark.textHint
                                      : AppColors.textHint),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem {
  final IconData icon;
  final String label;
  const _TabItem({required this.icon, required this.label});
}
