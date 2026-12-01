import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:hr_app/core/constants/app_constants.dart';

const fontFamily = 'Cairo';
const secondaryColor = Color.fromARGB(255, 30, 63, 107);

/// Brand amber accent for primary actions and active shift state.
const primaryColor = Color(0xFFFFC107);

/// Ink neutral ramp (unslop dark ink palette)
const bg = Color(0xFF0B0D14);
const _surfaceCard = Color(0xFF11141C);
const _surfaceRaised = Color(0xFF1A1E28);
const _surfaceHighest = Color(0xFF232836);
const _textPrimary = Color(0xFFEEF0F5);
const _textSecondary = Color(0xFFA3A9B8);
const _hairline = Color(0x14EEF0F5); // 8% primary text

final themeData = ThemeData(
  fontFamily: fontFamily,
  textTheme:
      const TextTheme(
        bodyLarge: TextStyle(color: _textPrimary, fontFamily: fontFamily, fontWeight: FontWeight.w400),
        bodyMedium: TextStyle(color: _textPrimary, fontFamily: fontFamily, fontWeight: FontWeight.w400),
        bodySmall: TextStyle(color: _textSecondary, fontFamily: fontFamily, fontWeight: FontWeight.w400),
        titleLarge: TextStyle(color: _textPrimary, fontFamily: fontFamily, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(color: _textPrimary, fontFamily: fontFamily, fontWeight: FontWeight.w500),
        titleSmall: TextStyle(color: _textPrimary, fontFamily: fontFamily, fontWeight: FontWeight.w500),
        labelLarge: TextStyle(color: _textPrimary, fontFamily: fontFamily, fontWeight: FontWeight.w500),
        labelMedium: TextStyle(color: _textSecondary, fontFamily: fontFamily, fontWeight: FontWeight.w500),
        labelSmall: TextStyle(color: _textSecondary, fontFamily: fontFamily, fontWeight: FontWeight.w400),
        headlineLarge: TextStyle(color: _textPrimary, fontFamily: fontFamily, fontWeight: FontWeight.w600),
        headlineMedium: TextStyle(color: _textPrimary, fontFamily: fontFamily, fontWeight: FontWeight.w600),
        headlineSmall: TextStyle(color: _textPrimary, fontFamily: fontFamily, fontWeight: FontWeight.w500),
        displayLarge: TextStyle(color: _textPrimary, fontFamily: fontFamily, fontWeight: FontWeight.w600),
        displayMedium: TextStyle(color: _textPrimary, fontFamily: fontFamily, fontWeight: FontWeight.w500),
        displaySmall: TextStyle(color: _textPrimary, fontFamily: fontFamily, fontWeight: FontWeight.w500),
      ).apply(
        fontFamily: fontFamily,
        bodyColor: _textPrimary,
        displayColor: _textPrimary,
      ),
  brightness: Brightness.dark,
  scaffoldBackgroundColor: bg,

  // ========== Card Theme ==========
  cardTheme: CardThemeData(
    color: _surfaceCard,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: _hairline),
    ),
    margin: EdgeInsets.zero,
  ),

  // ========== Dialog & Sheet Themes ==========
  dialogTheme: DialogThemeData(
    backgroundColor: _surfaceCard,
    surfaceTintColor: Colors.transparent,
    titleTextStyle: const TextStyle(
      color: _textPrimary,
      fontFamily: fontFamily,
      fontSize: 18,
      fontWeight: FontWeight.w600,
    ),
    contentTextStyle: const TextStyle(
      color: _textSecondary,
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: _hairline),
    ),
  ),

  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: _surfaceCard,
    surfaceTintColor: Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    showDragHandle: true,
    dragHandleColor: Color(0x33EEF0F5),
  ),

  // ========== Input Fields Theme ==========
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: _surfaceRaised,
    hintStyle: const TextStyle(
      color: Color(0xFF7A8296),
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
    ),
    labelStyle: const TextStyle(
      color: _textSecondary,
      fontFamily: fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: _hairline),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: _hairline),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: primaryColor, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: MyColors.errorColor),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: MyColors.errorColor, width: 1.5),
    ),
  ),

  // ========== Button Themes ==========
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: primaryColor,
      foregroundColor: const Color(0xFF0B0D14),
      elevation: 0,
      textStyle: const TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 15,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    ),
  ),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: _textPrimary,
      side: const BorderSide(color: Color(0x24EEF0F5)),
      textStyle: const TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w500,
        fontSize: 15,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    ),
  ),

  // ========== AppBar ==========
  appBarTheme: const AppBarTheme(
    backgroundColor: bg,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: true,
    systemOverlayStyle: SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
    iconTheme: IconThemeData(color: _textPrimary, size: 20),
    titleTextStyle: TextStyle(
      color: _textPrimary,
      fontFamily: fontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 18,
    ),
  ),

  primaryColor: primaryColor,

  // ========== Divider ==========
  dividerTheme: const DividerThemeData(
    color: _hairline,
    thickness: 1,
    space: 1,
  ),

  // ========== Floating Action Button ==========
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: primaryColor,
    foregroundColor: const Color(0xFF0B0D14),
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  ),

  // ========== Text Selection & Context Menu ==========
  textSelectionTheme: TextSelectionThemeData(
    cursorColor: primaryColor,
    selectionColor: primaryColor.withValues(alpha: 0.30),
    selectionHandleColor: primaryColor,
  ),

  popupMenuTheme: PopupMenuThemeData(
    color: _surfaceCard,
    textStyle: const TextStyle(color: _textPrimary, fontFamily: fontFamily),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: _hairline),
    ),
  ),

  colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.amber).copyWith(
    secondary: secondaryColor,
    brightness: Brightness.dark,
    surface: _surfaceCard,
    surfaceContainer: _surfaceRaised,
    surfaceContainerHigh: _surfaceHighest,
    onSurface: _textPrimary,
    onSurfaceVariant: _textSecondary,
    onSecondary: _textPrimary,
    onPrimary: const Color(0xFF0B0D14),
    outline: _hairline,
  ),
);
