import 'package:flutter/material.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/text_styles.dart';

class PersonalityToggle<T> extends StatelessWidget {
  final String title;
  final T optionA;
  final String labelA;
  final T optionB;
  final String labelB;
  final T? selectedValue;
  final ValueChanged<T> onSelected;

  const PersonalityToggle({
    super.key,
    required this.title,
    required this.optionA,
    required this.labelA,
    required this.optionB,
    required this.labelB,
    required this.selectedValue,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textGray,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _PersonalityButton(
                label: labelA,
                isSelected: selectedValue == optionA,
                onTap: () => onSelected(optionA),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _PersonalityButton(
                label: labelB,
                isSelected: selectedValue == optionB,
                onTap: () => onSelected(optionB),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PersonalityButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PersonalityButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.buttonBlue : AppColors.primary,
          border: Border.all(
            color: isSelected ? AppColors.buttonBlue : const Color(0xFFE5E7EB),
            width: 1.0,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: isSelected
              ? TextStyles.chipSelectedText
              : TextStyles.chipUnselectedText,
        ),
      ),
    );
  }
}
