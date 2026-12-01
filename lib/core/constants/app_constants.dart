import 'package:flutter/material.dart';

class AppConstants {
  static const baseUrl = 'https://hr.emenu.club/api/v1';
  static const kVerifyEmail = 'برجاء تاكيد الحساب';
}

class MyColors {
  // Ink-tinted dark surfaces (unslop Ink ramp)
  static const Color greyColor = Color(0xFF1A1E28);
  static const Color cardColor = Color(0xFF11141C);

  // Primary accent (brand amber)
  static const Color primaryColor = Color(0xFFFFC107);
  static const Color primaryLight = Color(0xFFFFD54F);

  // Secondary
  static const Color secondaryColor = Color(0xFF1E3F6B);

  // Semantic colors (toned for dark ink surfaces)
  static const Color successColor = Color(0xFF4CC38A);
  static const Color errorColor = Color(0xFFE5484D);
  static const Color warningColor = Color(0xFFF59E0B);
}
