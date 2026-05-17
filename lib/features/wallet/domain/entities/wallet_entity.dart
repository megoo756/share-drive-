enum WalletTransactionType {
  topUp,
  tripPayment,
  refund,
  bonus,
  commission,   // platform commission earned (admin view)
}

class WalletTransaction {
  final String id;
  final WalletTransactionType type;
  final double amount;
  final String description;
  final DateTime createdAt;
  final int? passengerCount; // for commission tracking

  const WalletTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.createdAt,
    this.passengerCount,
  });

  bool get isCredit =>
      type == WalletTransactionType.topUp ||
      type == WalletTransactionType.refund ||
      type == WalletTransactionType.bonus;

  String get typeLabel {
    switch (type) {
      case WalletTransactionType.topUp:       return 'Top Up';
      case WalletTransactionType.tripPayment: return 'Trip Payment';
      case WalletTransactionType.refund:      return 'Refund';
      case WalletTransactionType.bonus:       return 'Bonus';
      case WalletTransactionType.commission:  return 'Commission';
    }
  }
}

class MockWalletData {
  static const double balance = 240.50;

  static List<WalletTransaction> get transactions {
    final now = DateTime.now();
    return [
      WalletTransaction(
        id: 'tx1', type: WalletTransactionType.topUp,
        amount: 200, description: 'Wallet top-up via card',
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      WalletTransaction(
        id: 'tx2', type: WalletTransactionType.tripPayment,
        amount: 75, description: 'Car ride · Downtown Cairo',
        createdAt: now.subtract(const Duration(hours: 3)),
        passengerCount: 1,
      ),
      WalletTransaction(
        id: 'tx3', type: WalletTransactionType.tripPayment,
        amount: 8, description: 'Bus · Route 72B',
        createdAt: now.subtract(const Duration(days: 1)),
        passengerCount: 1,
      ),
      WalletTransaction(
        id: 'tx4', type: WalletTransactionType.bonus,
        amount: 25, description: 'Referral bonus — 5 friends joined',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      WalletTransaction(
        id: 'tx5', type: WalletTransactionType.tripPayment,
        amount: 150, description: 'Carpool · Cairo → Alexandria',
        createdAt: now.subtract(const Duration(days: 3)),
        passengerCount: 2,
      ),
      WalletTransaction(
        id: 'tx6', type: WalletTransactionType.topUp,
        amount: 100, description: 'Wallet top-up via Vodafone Cash',
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      WalletTransaction(
        id: 'tx7', type: WalletTransactionType.refund,
        amount: 45, description: 'Cancelled trip refund',
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      WalletTransaction(
        id: 'tx8', type: WalletTransactionType.tripPayment,
        amount: 35, description: 'Scooter ride · Zamalek → Tahrir',
        createdAt: now.subtract(const Duration(days: 6)),
        passengerCount: 1,
      ),
    ];
  }
}
