import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_drive/features/wallet/domain/entities/wallet_entity.dart';

class WalletState {
  final double balance;
  final List<WalletTransaction> transactions;
  final bool isLoading;

  const WalletState({
    this.balance = MockWalletData.balance,
    this.transactions = const [],
    this.isLoading = false,
  });

  WalletState copyWith({
    double? balance,
    List<WalletTransaction>? transactions,
    bool? isLoading,
  }) =>
      WalletState(
        balance: balance ?? this.balance,
        transactions: transactions ?? this.transactions,
        isLoading: isLoading ?? this.isLoading,
      );
}

class WalletNotifier extends StateNotifier<WalletState> {
  WalletNotifier()
      : super(WalletState(
          balance: MockWalletData.balance,
          transactions: MockWalletData.transactions,
        ));

  Future<void> topUp(double amount) async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 800));
    final tx = WalletTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      type: WalletTransactionType.topUp,
      amount: amount,
      description: 'Wallet top-up',
      createdAt: DateTime.now(),
    );
    state = state.copyWith(
      isLoading: false,
      balance: state.balance + amount,
      transactions: [tx, ...state.transactions],
    );
  }

  void deductForTrip(double amount, String description) {
    final tx = WalletTransaction(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      type: WalletTransactionType.tripPayment,
      amount: amount,
      description: description,
      createdAt: DateTime.now(),
    );
    state = state.copyWith(
      balance: (state.balance - amount).clamp(0, double.infinity),
      transactions: [tx, ...state.transactions],
    );
  }
}

final walletProvider = StateNotifierProvider<WalletNotifier, WalletState>(
  (ref) => WalletNotifier(),
);
