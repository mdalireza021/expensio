class Budget {
  final int? id;
  final double amount;
  final String month; // Format: 'yyyy-MM', e.g. '2026-07'

  const Budget({
    this.id,
    required this.amount,
    required this.month,
  });

  Budget copyWith({
    int? id,
    double? amount,
    String? month,
  }) {
    return Budget(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      month: month ?? this.month,
    );
  }
}
