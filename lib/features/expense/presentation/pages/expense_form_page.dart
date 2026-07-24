import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/app_notification_service.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../category/presentation/controllers/category_controller.dart';
import '../../../category/domain/entities/category.dart';
import '../../../settings/presentation/controllers/settings_controller.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/payment_method.dart';
import '../controllers/expense_controller.dart';

class ExpenseFormPage extends ConsumerStatefulWidget {
  final Expense? expense;
  final bool isEdit;

  const ExpenseFormPage({super.key, this.expense, this.isEdit = false});

  @override
  ConsumerState<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends ConsumerState<ExpenseFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  final _descriptionController = TextEditingController();

  Category? _selectedCategory;
  PaymentMethod? _selectedPaymentMethod;
  DateTime _selectedDate = DateTime.now();
  String? _receiptImagePath;

  @override
  void initState() {
    super.initState();
    if (widget.expense != null) {
      _titleController.text = widget.expense!.title;
      _amountController.text = widget.expense!.amount.toString();
      _notesController.text = widget.expense!.notes ?? '';
      _descriptionController.text = widget.expense!.description ?? '';
      _selectedDate = widget.expense!.expenseDate;
      _receiptImagePath = widget.expense!.receiptImagePath;
      _selectedCategory = widget.expense!.category;
      _selectedPaymentMethod = widget.expense!.paymentMethod;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final categories = ref.read(categoryControllerProvider).valueOrNull ?? [];
        final paymentMethods = ref.read(expenseControllerProvider).valueOrNull?.paymentMethods ?? const [];
        final settings = ref.read(settingsControllerProvider);

        if (categories.isNotEmpty) {
          setState(() {
            _selectedCategory = categories.firstWhere(
              (c) => c.id == settings.defaultCategoryId,
              orElse: () => categories.first,
            );
          });
        }
        if (paymentMethods.isNotEmpty) {
          setState(() {
            _selectedPaymentMethod = paymentMethods.firstWhere(
              (pm) => pm.id == settings.defaultPaymentMethodId,
              orElse: () => paymentMethods.first,
            );
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              brightness: Theme.of(context).brightness,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      AppNotificationService.showWarning(
        title: 'Error',
        message: 'Please select a category.',
      );
      return;
    }
    if (_selectedPaymentMethod == null) {
      AppNotificationService.showWarning(
        title: 'Error',
        message: 'Please select a payment method.',
      );
      return;
    }

    final amountText = _amountController.text.trim();
    final double? amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      AppNotificationService.showWarning(
        title: 'Error',
        message: 'Please enter a valid amount greater than zero.',
      );
      return;
    }

    if (amountText.contains('.')) {
      final parts = amountText.split('.');
      if (parts.length > 2 || parts[1].length > 2) {
        AppNotificationService.showWarning(
          title: 'Error',
          message: 'Amount cannot have more than 2 decimal places.',
        );
        return;
      }
    }

    final now = DateTime.now();
    final expense = Expense(
      id: widget.isEdit ? widget.expense?.id : null,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
      amount: amount,
      category: _selectedCategory!,
      paymentMethod: _selectedPaymentMethod!,
      expenseDate: _selectedDate,
      createdAt: widget.isEdit ? (widget.expense?.createdAt ?? now) : now,
      updatedAt: now,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      receiptImagePath: _receiptImagePath,
    );

    final expenseController = ref.read(expenseControllerProvider.notifier);
    final success = widget.isEdit
        ? await expenseController.updateExpense(expense)
        : await expenseController.addExpense(expense);

    if (success && mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final expenseState = ref.watch(expenseControllerProvider);

    return Scaffold(
      appBar: CustomAppBar(
        title: widget.isEdit ? 'Edit Expense' : 'Add Expense',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Amount Field
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Amount',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            CurrencyFormatter.defaultCurrency.symbol,
                            style: theme.textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IntrinsicWidth(
                            child: TextFormField(
                              controller: _amountController,
                              style: theme.textTheme.displayMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              textAlign: TextAlign.center,
                              decoration: const InputDecoration(
                                hintText: '0.00',
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                filled: false,
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) return '';
                                if (double.tryParse(val.trim()) == null) return '';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Form Details Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          hintText: 'Expense Title (e.g. Starbucks Coffee)',
                          prefixIcon: Icon(Icons.title_rounded),
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please enter a title';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          hintText: 'Description (optional)',
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                        textCapitalization: TextCapitalization.sentences,
                      ),
                      const SizedBox(height: 16),

                      // Category Selector
                      _buildSelectorTile(
                        icon: Icons.category_outlined,
                        title: 'Category',
                        value: _selectedCategory?.name ?? 'Select Category',
                        color: _selectedCategory != null ? Color(_selectedCategory!.colorValue) : null,
                        iconData: _selectedCategory != null
                            ? IconData(_selectedCategory!.iconCode, fontFamily: 'MaterialIcons')
                            : null,
                        onTap: _showCategoryPicker,
                      ),
                      const SizedBox(height: 16),

                      // Payment Method Selector
                      _buildSelectorTile(
                        icon: Icons.payment_outlined,
                        title: 'Payment Method',
                        value: _selectedPaymentMethod?.name ?? 'Select Payment Method',
                        color: _selectedPaymentMethod != null ? Color(_selectedPaymentMethod!.colorValue) : null,
                        iconData: _selectedPaymentMethod != null
                            ? IconData(_selectedPaymentMethod!.iconCode, fontFamily: 'MaterialIcons')
                            : null,
                        onTap: _showPaymentPicker,
                      ),
                      const SizedBox(height: 16),

                      // Date Picker
                      _buildSelectorTile(
                        icon: Icons.calendar_today_rounded,
                        title: 'Date',
                        value: DateFormat('MMM dd, yyyy').format(_selectedDate),
                        onTap: () => _selectDate(context),
                      ),
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          hintText: 'Add Notes...',
                          prefixIcon: Icon(Icons.notes_rounded),
                        ),
                        maxLines: 2,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Receipt Attachment Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Attach Receipt',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.2,
                            ),
                          ),
                          if (_receiptImagePath != null)
                            TextButton.icon(
                              onPressed: () => setState(() => _receiptImagePath = null),
                              icon: const Icon(Icons.delete_forever_rounded, size: 16, color: AppColors.error),
                              label: const Text('Clear', style: TextStyle(color: AppColors.error)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_receiptImagePath == null)
                        GestureDetector(
                          onTap: _simulateReceiptPick,
                          child: Container(
                            height: 100,
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.bgDark : AppColors.bgLight,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isDark ? AppColors.borderDark : AppColors.borderLight,
                                style: BorderStyle.solid,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add_photo_alternate_rounded,
                                    size: 32, color: theme.colorScheme.primary),
                                const SizedBox(height: 6),
                                Text(
                                  'Tap to upload simulated receipt',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.bgDark : AppColors.bgLight,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark ? AppColors.borderDark : AppColors.borderLight,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(Icons.receipt_rounded, color: theme.colorScheme.primary),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Receipt Attached',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    Text(
                                      _receiptImagePath!.split('/').last,
                                      style: TextStyle(
                                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                        fontSize: 11,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Submit Button
                PrimaryButton(
                  text: widget.isEdit ? 'Update Expense' : 'Save Expense',
                  isLoading: expenseState.valueOrNull?.isSaving ?? false,
                  onPressed: _submit,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectorTile({
    required IconData icon,
    required String title,
    required String value,
    Color? color,
    IconData? iconData,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.bgDark : AppColors.bgLight,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Row(
              children: [
                if (iconData != null && color != null) ...[
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(iconData, color: color, size: 14),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color ?? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCategoryPicker() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateSheet) {
            final categoriesState = ref.watch(categoryControllerProvider);
            final categories = categoriesState.valueOrNull ?? [];

            return Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.only(left: 20, right: 20, top: 24, bottom: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Select Category',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: categories.isEmpty
                        ? const Text('No categories available.')
                        : GridView.builder(
                            shrinkWrap: true,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.85,
                            ),
                            itemCount: categories.length,
                            itemBuilder: (context, idx) {
                              final cat = categories[idx];
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedCategory = cat;
                                  });
                                  Navigator.of(context).pop();
                                },
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Color(cat.colorValue).withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                        border: _selectedCategory?.id == cat.id
                                            ? Border.all(color: Color(cat.colorValue), width: 2)
                                            : null,
                                      ),
                                      child: Icon(
                                        IconData(cat.iconCode, fontFamily: 'MaterialIcons'),
                                        color: Color(cat.colorValue),
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      cat.name,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: _selectedCategory?.id == cat.id ? FontWeight.bold : FontWeight.normal,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showPaymentPicker() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateSheet) {
            final paymentMethods = ref.watch(expenseControllerProvider).valueOrNull?.paymentMethods ?? const [];

            return Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.only(left: 20, right: 20, top: 24, bottom: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Select Payment Method',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: paymentMethods.isEmpty
                        ? const Text('No payment methods available.')
                        : GridView.builder(
                            shrinkWrap: true,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 12,
                              childAspectRatio: 1.1,
                            ),
                            itemCount: paymentMethods.length,
                            itemBuilder: (context, idx) {
                              final pm = paymentMethods[idx];
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedPaymentMethod = pm;
                                  });
                                  Navigator.of(context).pop();
                                },
                                child: Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Color(pm.colorValue).withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                        border: _selectedPaymentMethod?.id == pm.id
                                            ? Border.all(color: Color(pm.colorValue), width: 2)
                                            : null,
                                      ),
                                      child: Icon(
                                        IconData(pm.iconCode, fontFamily: 'MaterialIcons'),
                                        color: Color(pm.colorValue),
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      pm.name,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: _selectedPaymentMethod?.id == pm.id ? FontWeight.bold : FontWeight.normal,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _simulateReceiptPick() {
    final receiptNum = 1 + (DateTime.now().millisecond % 3);
    setState(() {
      _receiptImagePath = '/assets/receipts/simulated_receipt_$receiptNum.png';
    });
    AppNotificationService.showSuccess(
      title: 'Receipt Selected',
      message: 'Simulated receipt attached successfully.',
    );
  }
}
