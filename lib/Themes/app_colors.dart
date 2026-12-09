import 'package:flutter/material.dart';

/// Single source of truth for the app's palette - both the central
/// [AppTheme] (for screens that read colors via `Theme.of(context)`) and
/// screens that are deliberately always-dark regardless of system theme
/// (Bill Preview & Checkout, Chef dashboard, Billing, Cashier dashboard,
/// etc.) reference these same constants instead of each hardcoding its
/// own copy. Change a tone here once and every screen using it follows.
class AppColors {
  AppColors._();

  // Brand indigo - same across both modes, reads fine against the dark
  // navy palette below and against the off-white light palette.
  static const Color brand = Color(0xFF5D5FEF);

  // ==========================================================
  // DARK PALETTE - the layered navy look (base < panel < card <
  // border, lightest last), originally hand-picked for the Bill
  // Preview & Checkout redesign and now the app-wide dark standard in
  // place of a flat single grey.
  // ==========================================================
  static const Color darkBgBase = Color(0xFF0c0e17);
  static const Color darkBgPanel = Color(0xFF131722);
  static const Color darkBgCard = Color(0xFF1a1f30);
  static const Color darkBgBorder = Color(0xFF242a3e);
  static const Color darkAsideBg = Color(0xFF111420);
  static const Color darkInnerCard = Color(0xFF171c2b);
  static const Color darkChipBg = Color(0xFF20273c);
  static const Color darkTextPrimary = Colors.white;
  static const Color darkTextMuted = Color(0xFF94a3b8);
  static const Color darkTextFaint = Color(0xFF64748b);

  // ==========================================================
  // LIGHT PALETTE - off-white equivalent of the same layering.
  // ==========================================================
  static const Color lightBgBase = Color(0xFFF7F8FA);
  static const Color lightBgPanel = Color(0xFFFFFFFF);
  static const Color lightBgCard = Color(0xFFFFFFFF);
  static const Color lightBgBorder = Color(0xFFE2E5EC);
  static const Color lightAsideBg = Color(0xFFF0F1F5);
  static const Color lightInnerCard = Color(0xFFFFFFFF);
  static const Color lightChipBg = Color(0xFFEDEFF5);
  static const Color lightTextPrimary = Color(0xFF1A1D29);
  static const Color lightTextMuted = Color(0xFF64748B);
  static const Color lightTextFaint = Color(0xFF94A3B8);
}
