import '../../../category/domain/entities/category.dart';
import 'payment_method.dart';

class Expense {
  final int? id;
  final String title;
  final String? description;
  final double amount;
  final Category category;
  final PaymentMethod paymentMethod;
  final DateTime expenseDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? notes;
  final String? receiptImagePath;

  const Expense({
    this.id,
    required this.title,
    this.description,
    required this.amount,
    required this.category,
    required this.paymentMethod,
    required this.expenseDate,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
    this.receiptImagePath,
  });

  Expense copyWith({
    int? id,
    String? title,
    String? description,
    double? amount,
    Category? category,
    PaymentMethod? paymentMethod,
    DateTime? expenseDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? notes,
    String? receiptImagePath,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      expenseDate: expenseDate ?? this.expenseDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
      receiptImagePath: receiptImagePath ?? this.receiptImagePath,
    );
  }
}
