import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppColors {
  static const background = Color(0xFFF2F2F7);
  static const surface = Color(0xFFFFFFFF);
  static const groupedBackground = Color(0xFFE5E5EA);
  static const primary = Color(0xFF007AFF);
  static const primaryDark = Color(0xFF0051D5);
  static const secondary = Color(0xFF5856D6);
  static const success = Color(0xFF34C759);
  static const warning = Color(0xFFFF9500);
  static const error = Color(0xFFFF3B30);
  static const label = Color(0xFF000000);
  static const secondaryLabel = Color(0x993C3C43);
  static const tertiaryLabel = Color(0x4D3C3C43);
  static const separator = Color(0xFFC6C6C8);
  static const fill = Color(0x1F787880);
  static const glass = Color(0xBFFFFFFF);
}

abstract final class AppTheme {
  static TextStyle get display => GoogleFonts.inter(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: AppColors.label,
        height: 1.1,
      );

  static TextStyle get title1 => GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: AppColors.label,
      );

  static TextStyle get title2 => GoogleFonts.inter(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: AppColors.label,
      );

  static TextStyle get title3 => GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.label,
      );

  static TextStyle get headline => GoogleFonts.inter(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: AppColors.label,
      );

  static TextStyle get body => GoogleFonts.inter(
        fontSize: 17,
        fontWeight: FontWeight.w400,
        color: AppColors.label,
      );

  static TextStyle get callout => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.label,
      );

  static TextStyle get subhead => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: AppColors.secondaryLabel,
      );

  static TextStyle get footnote => GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: AppColors.secondaryLabel,
      );

  static TextStyle get caption => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.tertiaryLabel,
      );

  static const radiusSmall = 10.0;
  static const radiusMedium = 14.0;
  static const radiusLarge = 20.0;
  static const radiusXLarge = 28.0;

  static BoxShadow get cardShadow => BoxShadow(
        color: Colors.black.withValues(alpha: 0.06),
        blurRadius: 24,
        offset: const Offset(0, 8),
      );

  static BoxShadow get subtleShadow => BoxShadow(
        color: Colors.black.withValues(alpha: 0.04),
        blurRadius: 12,
        offset: const Offset(0, 4),
      );
}
