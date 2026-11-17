import 'package:flutter/material.dart';

/// Central place for all app colors.
/// Usage: ColorsResource.primaryPurple
class ColorsResource {
  ColorsResource._();

  // ==================== PRIMARY COLORS ====================
  static const Color primaryPurple = Color(0xFF6C4DF6);
  static const Color primaryPurpleLight = Color(0xFF8B76F5);
  static const Color primaryPurpleDark = Color(0xFF4A30C9);
  static const Color primaryPurpleBg = Color(0xFFF3F0FF);
  static const Color lightPurple = Color(0xFF8B76F5);

  // ==================== BACKGROUNDS ====================
  static const Color backgroundLight = Color(0xFFF8F9FB);
  static const Color backgroundWhite = Colors.white;
  static const Color backgroundGrey = Color(0xFFF5F5F5);

  // ==================== TEXT COLORS ====================
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textTertiary = Color(0xFF999999);
  static const Color textLight = Color(0xFF8A8DB0);
  static const Color textGrey = Color(0xFF8A8DB0);
  static const Color textDark = Color(0xFF333333);

  // ==================== STATUS COLORS ====================
  static const Color success = Color(0xFF4CAF50);
  static const Color successLight = Color(0xFFE8F5E9);
  static const Color error = Color(0xFFE53935);
  static const Color errorLight = Color(0xFFFFEBEE);
  static const Color warning = Color(0xFFFF9800);
  static const Color warningLight = Color(0xFFFFF3E0);
  static const Color info = Color(0xFF2196F3);
  static const Color infoLight = Color(0xFFE3F2FD);
  static const Color pink = Color(0xFFE91E63);
  static const Color green = Color(0xFF4CAF50);
  static const Color blue = Color(0xFF2196F3);
  static const Color red = Color(0xFFE53935);
  static const Color orange = Color(0xFFFF9800);

  // ==================== GREY SCALE ====================
  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey400 = Color(0xFFBDBDBD);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey600 = Color(0xFF757575);
  static const Color grey700 = Color(0xFF616161);
  static const Color grey800 = Color(0xFF424242);
  static const Color grey900 = Color(0xFF212121);

  // ==================== BORDERS & DIVIDERS ====================
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderLight = Color(0xFFEEEEEE);
  static const Color divider = Color(0xFFF0F0F0);

  // ==================== SHADOWS ====================
  static const Color shadowLight = Color(0x0D000000);
  static const Color shadowMedium = Color(0x1A000000);
  static const Color shadowDark = Color(0x33000000);
}