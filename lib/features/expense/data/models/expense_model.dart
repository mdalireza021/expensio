import '../../../category/domain/entities/category.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/payment_method.dart';

class ExpenseModel extends Expense {
  const ExpenseModel({
    super.id,
    required super.title,
    super.description,
    required super.amount,
    required super.category,
    required super.paymentMethod,
    required super.expenseDate,
    required super.createdAt,
    required super.updatedAt,
    super.notes,
    super.receiptImagePath,
  });

  factory ExpenseModel.fromJoinMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      amount: map['amount'] as double,
      category: Category(
        id: map['category_id'] as int,
        name: map['category_name'] as String,
        iconCode: map['category_icon'] as int,
        colorValue: map['category_color'] as int,
        isDefault: (map['category_default'] as int) == 1,
      ),
      paymentMethod: PaymentMethod(
        id: map['payment_method_id'] as int,
        name: map['payment_name'] as String,
        iconCode: map['payment_icon'] as int,
        colorValue: map['payment_color'] as int,
        isDefault: (map['payment_default'] as int) == 1,
      ),
      expenseDate: DateTime.parse(map['expense_date'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      notes: map['notes'] as String?,
      receiptImagePath: map['receipt_image_path'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'amount': amount,
      'category_id': category.id,
      'payment_method_id': paymentMethod.id,
      'expense_date': expenseDate.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'notes': notes,
      'receipt_image_path': receiptImagePath,
    };
  }

  factory ExpenseModel.fromEntity(Expense entity) {
    return ExpenseModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      amount: entity.amount,
      category: entity.category,
      paymentMethod: entity.paymentMethod,
      expenseDate: entity.expenseDate,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      notes: entity.notes,
      receiptImagePath: entity.receiptImagePath,
    );
  }
}
