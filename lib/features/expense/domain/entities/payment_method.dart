class PaymentMethod {
  final int? id;
  final String name;
  final int iconCode;
  final int colorValue;
  final bool isDefault;

  const PaymentMethod({
    this.id,
    required this.name,
    required this.iconCode,
    required this.colorValue,
    this.isDefault = false,
  });
}
