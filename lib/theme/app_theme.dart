import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF059669);
  static const Color primaryLight = Color(0xFF10B981);
  static const Color backgroundGradientStart = Color(0xFFECFDF5);
  static const Color backgroundGradientEnd = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF1F2937);
  static const Color textGrey = Color(0xFF6B7280);
  static const Color inputBorder = Color(0xFFE5E7EB);
  static const Color white = Colors.white;
  static const Color cardBorder = Color(0xFFADAEBC);
}

class AppTextStyles {
  static const TextStyle heading = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.w800,
    color: AppColors.textDark,
  );

  static const TextStyle subheading = TextStyle(
    fontSize: 14,
    height: 1.35,
    color: AppColors.textGrey,
  );

  static const TextStyle label = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.textDark,
  );

  static const TextStyle link = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );
}

BoxDecoration get appBackground => const BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[
      AppColors.backgroundGradientStart,
      AppColors.backgroundGradientEnd,
    ],
  ),
);
