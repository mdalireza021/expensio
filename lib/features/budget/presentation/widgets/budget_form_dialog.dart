import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/budget.dart';
import '../controllers/budget_controller.dart';

class BudgetFormDialog extends ConsumerStatefulWidget {
  final Budget? budget;

  const BudgetFormDialog({super.key, this.budget});

  @override
  ConsumerState<BudgetFormDialog> createState() => _BudgetFormDialogState();
}

class _BudgetFormDialogState extends ConsumerState<BudgetFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  late String _selectedMonth;
  late List<Map<String, String>> _monthOptions;

  @override
  void initState() {
    super.initState();
    _monthOptions = _generateMonthOptions();

    if (widget.budget != null) {
      _amountController.text = widget.budget!.amount.toStringAsFixed(2);
      _selectedMonth = widget.budget!.month;
    } else {
      _selectedMonth = DateFormat('yyyy-MM').format(DateTime.now());
    }

    if (!_monthOptions.any((opt) => opt['value'] == _selectedMonth)) {
      final parsedDate = DateFormat('yyyy-MM').parse(_selectedMonth);
      _monthOptions.insert(0, {
        'display': DateFormat('MMMM yyyy').format(parsedDate),
        'value': _selectedMonth,
      });
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  List<Map<String, String>> _generateMonthOptions() {
    final list = <Map<String, String>>[];
    final now = DateTime.now();
    for (int i = -6; i <= 12; i++) {
      final date = DateTime(now.year, now.month + i, 1);
      final display = DateFormat('MMMM yyyy').format(date);
      final value = DateFormat('yyyy-MM').format(date);
      list.add({'display': display, 'value': value});
    }
    return list;
  }

  void _saveBudget() async {
    if (_formKey.currentState!.validate()) {
      final amount = double.tryParse(_amountController.text) ?? 0.0;
      await ref.read(budgetControllerProvider.notifier).setBudget(amount, _selectedMonth);
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final budgetState = ref.watch(budgetControllerProvider);

    return Dialog(
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.budget == null ? 'Set Monthly Budget' : 'Edit Monthly Budget',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Month Dropdown
              Text(
                'Target Month',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedMonth,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: isDark ? AppColors.borderDark.withValues(alpha: 0.3) : AppColors.borderLight.withValues(alpha: 0.3),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                    ),
                  ),
                ),
                dropdownColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                items: _monthOptions.map((opt) {
                  return DropdownMenuItem<String>(
                    value: opt['value'],
                    child: Text(
                      opt['display']!,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                }).toList(),
                onChanged: widget.budget != null
                    ? null
                    : (val) {
                        if (val != null) {
                          setState(() {
                            _selectedMonth = val;
                          });
                        }
                      },
              ),
              const SizedBox(height: 20),

              // Budget Limit Input
              Text(
                'Budget Limit',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  prefixText: '${CurrencyFormatter.defaultCurrency.symbol} ',
                  hintText: '0.00',
                  filled: true,
                  fillColor: isDark ? AppColors.borderDark.withValues(alpha: 0.3) : AppColors.borderLight.withValues(alpha: 0.3),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(
                      color: isDark ? AppColors.borderDark : AppColors.borderLight,
                    ),
                  ),
                ),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a budget amount';
                  }
                  final amount = double.tryParse(val);
                  if (amount == null || amount <= 0) {
                    return 'Please enter a valid positive number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Save button
              PrimaryButton(
                text: 'Save Budget',
                isLoading: budgetState.valueOrNull?.isSaving ?? false,
                onPressed: _saveBudget,
              ),
              const SizedBox(height: 8),

              // Cancel button
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
