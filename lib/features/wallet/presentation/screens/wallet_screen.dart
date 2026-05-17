import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_drive/core/constants/app_colors.dart';
import 'package:share_drive/core/constants/app_text_styles.dart';
import 'package:share_drive/core/constants/commission_config.dart';
import 'package:share_drive/features/wallet/domain/entities/wallet_entity.dart';
import 'package:share_drive/features/wallet/presentation/providers/wallet_provider.dart';
import 'package:share_drive/shared/widgets/shared_widgets.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(walletProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('My Wallet')),
      body: Column(children: [
        // ── Balance Card ────────────────────────────────
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.35),
                blurRadius: 20, offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Row(children: [
              const Icon(Icons.account_balance_wallet_rounded,
                  color: Colors.white70, size: 18),
              const SizedBox(width: 8),
              Text('Available Balance',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: Colors.white70)),
            ]),
            const SizedBox(height: 10),
            Text(
              '${wallet.balance.toStringAsFixed(2)} EGP',
              style: AppTextStyles.displayLarge
                  .copyWith(color: Colors.white, fontSize: 36),
            ),
            const SizedBox(height: 20),
            Row(children: [
              _WalletAction(icon: Icons.add_rounded, label: 'Top Up',
                  onTap: () => _showTopUpSheet(context, ref)),
              const SizedBox(width: 12),
              _WalletAction(icon: Icons.history_rounded, label: 'History',
                  onTap: () {}),
              const SizedBox(width: 12),
              _WalletAction(icon: Icons.send_rounded, label: 'Transfer',
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Coming soon!')))),
            ]),
          ]),
        ),

        // ── Commission Info ─────────────────────────────
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.info.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.info.withOpacity(0.2)),
          ),
          child: Row(children: [
            const Icon(Icons.info_outline_rounded,
                color: AppColors.info, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Platform earns ${CommissionConfig.perPassengerEgp.toStringAsFixed(0)} EGP per passenger per trip. '
                'Carpool with 3 passengers = ${CommissionConfig.carpoolCommission(3).toStringAsFixed(0)} EGP commission.',
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.info),
              ),
            ),
          ]),
        ),

        const SizedBox(height: 16),

        // ── Transactions ────────────────────────────────
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: SectionHeader(title: 'Recent Transactions'),
        ),
        const SizedBox(height: 8),

        Expanded(
          child: wallet.transactions.isEmpty
              ? const EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No transactions yet',
                  subtitle: 'Your history will appear here',
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: wallet.transactions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) =>
                      _TransactionTile(tx: wallet.transactions[i]),
                ),
        ),
      ]),
    );
  }

  void _showTopUpSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TopUpSheet(
        onTopUp: (amount) {
          ref.read(walletProvider.notifier).topUp(amount);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  '${amount.toStringAsFixed(0)} EGP added to wallet!'),
              backgroundColor: AppColors.success,
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _WalletAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _WalletAction(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(height: 4),
            Text(label,
                style: AppTextStyles.labelSmall
                    .copyWith(color: Colors.white)),
          ]),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
class _TransactionTile extends StatelessWidget {
  final WalletTransaction tx;
  const _TransactionTile({required this.tx});

  Color get _color {
    switch (tx.type) {
      case WalletTransactionType.topUp:       return AppColors.success;
      case WalletTransactionType.tripPayment: return AppColors.error;
      case WalletTransactionType.refund:      return AppColors.info;
      case WalletTransactionType.bonus:       return AppColors.warning;
      case WalletTransactionType.commission:  return AppColors.driverColor;
    }
  }

  IconData get _icon {
    switch (tx.type) {
      case WalletTransactionType.topUp:       return Icons.add_circle_outline;
      case WalletTransactionType.tripPayment: return Icons.directions_car_outlined;
      case WalletTransactionType.refund:      return Icons.replay_rounded;
      case WalletTransactionType.bonus:       return Icons.card_giftcard_rounded;
      case WalletTransactionType.commission:  return Icons.percent_rounded;
    }
  }

  String get _timeLabel {
    final diff = DateTime.now().difference(tx.createdAt);
    if (diff.inMinutes < 60)  return '${diff.inMinutes}m ago';
    if (diff.inHours   < 24)  return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(children: [
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
            color: _color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(_icon, color: _color, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Text(tx.description, style: AppTextStyles.labelLarge),
            Row(children: [
              Text(_timeLabel, style: AppTextStyles.captionText),
              if (tx.passengerCount != null) ...[
                const SizedBox(width: 8),
                Text(
                  '${tx.passengerCount} passenger${tx.passengerCount! > 1 ? 's' : ''}',
                  style: AppTextStyles.captionText
                      .copyWith(color: AppColors.textSecondary),
                ),
              ],
            ]),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(
            '${tx.isCredit ? '+' : '-'}${tx.amount.toStringAsFixed(0)} EGP',
            style: AppTextStyles.labelLarge.copyWith(
              color: tx.isCredit ? AppColors.success : AppColors.error,
            ),
          ),
          if (tx.type == WalletTransactionType.tripPayment &&
              tx.passengerCount != null)
            Text(
              '${CommissionConfig.carCommission(tx.passengerCount!).toStringAsFixed(0)} EGP platform',
              style: AppTextStyles.captionText
                  .copyWith(color: AppColors.info),
            ),
        ]),
      ]),
    );
  }
}

// ─────────────────────────────────────────────────────────
// Top-Up Sheet
// ─────────────────────────────────────────────────────────
class _TopUpSheet extends StatefulWidget {
  final void Function(double) onTopUp;
  const _TopUpSheet({required this.onTopUp});

  @override
  State<_TopUpSheet> createState() => _TopUpSheetState();
}

class _TopUpSheetState extends State<_TopUpSheet> {
  double? _selected;
  final _ctrl = TextEditingController();
  static const _amounts = [50.0, 100.0, 200.0, 500.0];

  // Payment methods
  String _method = 'card';
  static const _methods = [
    {'id': 'card',    'label': 'Credit / Debit Card',  'icon': Icons.credit_card_rounded},
    {'id': 'voda',    'label': 'Vodafone Cash',         'icon': Icons.phone_android_rounded},
    {'id': 'etisalat','label': 'Etisalat Cash',         'icon': Icons.phone_android_rounded},
    {'id': 'fawry',   'label': 'Fawry',                'icon': Icons.store_rounded},
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          Center(
            child: Container(width: 36, height: 4,
                decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2))),
          ),
          const SizedBox(height: 20),
          Text('Top Up Wallet', style: AppTextStyles.headingMedium),
          const SizedBox(height: 20),

          // Quick amounts
          Text('Select Amount', style: AppTextStyles.labelLarge),
          const SizedBox(height: 10),
          Row(
            children: _amounts.map((a) {
              final sel = _selected == a;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _selected = a;
                      _ctrl.text = a.toStringAsFixed(0);
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: sel
                            ? AppColors.primary.withOpacity(0.08)
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: sel ? AppColors.primary : AppColors.border,
                          width: sel ? 1.5 : 1,
                        ),
                      ),
                      child: Center(
                        child: Text('${a.toStringAsFixed(0)} EGP',
                            style: AppTextStyles.labelMedium.copyWith(
                              color: sel
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            )),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // Custom amount
          TextField(
            controller: _ctrl,
            keyboardType: TextInputType.number,
            onChanged: (v) => setState(
                () => _selected = double.tryParse(v)),
            decoration: InputDecoration(
              labelText: 'Or enter amount (min 10 EGP)',
              prefixText: 'EGP  ',
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                      color: AppColors.primary, width: 1.5)),
            ),
          ),
          const SizedBox(height: 20),

          // Payment methods
          Text('Payment Method', style: AppTextStyles.labelLarge),
          const SizedBox(height: 10),
          ..._methods.map((m) {
            final sel = _method == m['id'] as String;
            return GestureDetector(
              onTap: () => setState(() => _method = m['id'] as String),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: sel
                      ? AppColors.primary.withOpacity(0.05)
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: sel ? AppColors.primary : AppColors.border,
                    width: sel ? 1.5 : 1,
                  ),
                ),
                child: Row(children: [
                  Icon(m['icon'] as IconData,
                      color: sel ? AppColors.primary : AppColors.textSecondary,
                      size: 20),
                  const SizedBox(width: 12),
                  Text(m['label'] as String,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: sel
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      )),
                  const Spacer(),
                  if (sel)
                    const Icon(Icons.check_circle_rounded,
                        color: AppColors.primary, size: 18),
                ]),
              ),
            );
          }),

          const SizedBox(height: 20),
          AppButton(
            label: _selected != null
                ? 'Add ${_selected!.toStringAsFixed(0)} EGP via ${_methods.firstWhere((m) => m['id'] == _method)['label']}'
                : 'Select Amount',
            onPressed: (_selected != null && _selected! >= 10)
                ? () => widget.onTopUp(_selected!)
                : null,
          ),
        ]),
      ),
    );
  }
}
