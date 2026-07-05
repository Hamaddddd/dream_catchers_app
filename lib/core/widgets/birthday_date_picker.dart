import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

Future<DateTime?> showBirthdayDatePicker(BuildContext context) {
  return showDatePicker(
    context: context,
    initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
    firstDate: DateTime(1900),
    lastDate: DateTime.now(),
    builder: (context, child) {
      return Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.buttonBlue,
            onPrimary: AppColors.primary,
            onSurface: AppColors.black,
          ),
        ),
        child: child!,
      );
    },
  );
}
