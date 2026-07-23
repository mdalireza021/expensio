import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class GenderSelector extends StatelessWidget {
  final String? selectedGender;
  final ValueChanged<String?> onChanged;

  const GenderSelector({
    super.key,
    required this.selectedGender,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final genders = [
      {'value': 'Male', 'icon': Icons.male_rounded, 'label': 'Male'},
      {'value': 'Female', 'icon': Icons.female_rounded, 'label': 'Female'},
      {'value': 'Other', 'icon': Icons.transgender_rounded, 'label': 'Other'},
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Gender',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: genders.map((g) {
              final isSelected = selectedGender == g['value'];
              final color = isSelected
                  ? theme.colorScheme.primary
                  : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight);

              return Expanded(
                child: GestureDetector(
                  onTap: () => onChanged(isSelected ? null : (g['value'] as String)),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? theme.colorScheme.primary
                            : (isDark ? AppColors.borderDark : AppColors.borderLight),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          g['icon'] as IconData,
                          color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                          size: 24,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          g['label'] as String,
                          style: TextStyle(
                            color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
