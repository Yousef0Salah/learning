import 'package:flutter/material.dart';
import 'app_colors.dart';

/// ═══════════════════════════════════════════════════════
///  LearningGuided — Typography System
///  JetBrains Mono for terminal/code feel
///  Cairo for Arabic UI text
/// ═══════════════════════════════════════════════════════

class AppTextStyles {
  AppTextStyles._();

  // ── Font Families ──────────────────────────────────────
  static const String _mono  = 'JetBrainsMono';
  static const String _cairo = 'Cairo';

  // ── Terminal Style (Mono) ──────────────────────────────
  static const TextStyle terminalLarge = TextStyle(
    fontFamily: _mono,
    fontSize: 18,
    color: AppColors.terminalGreen,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.5,
  );

  static const TextStyle terminalMedium = TextStyle(
    fontFamily: _mono,
    fontSize: 13,
    color: AppColors.terminalGray,
    letterSpacing: 0.3,
  );

  static const TextStyle terminalSmall = TextStyle(
    fontFamily: _mono,
    fontSize: 11,
    color: AppColors.terminalDimGray,
    letterSpacing: 0.2,
  );

  static const TextStyle terminalStatus = TextStyle(
    fontFamily: _mono,
    fontSize: 12,
    color: AppColors.terminalCyan,
    letterSpacing: 0.5,
  );

  // ── Heading Styles ─────────────────────────────────────
  static const TextStyle h1 = TextStyle(
    fontFamily: _cairo,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.terminalWhite,
    height: 1.3,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: _cairo,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.terminalWhite,
    height: 1.3,
  );

  static const TextStyle h3 = TextStyle(
    fontFamily: _cairo,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.terminalWhite,
    height: 1.3,
  );

  // ── Body Styles ────────────────────────────────────────
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: _cairo,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.terminalWhite,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: _cairo,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.terminalGray,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: _cairo,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.terminalGray,
    height: 1.4,
  );

  // ── Label / Tag Styles ─────────────────────────────────
  static const TextStyle labelPrimary = TextStyle(
    fontFamily: _mono,
    fontSize: 12,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
    letterSpacing: 1.0,
  );

  static const TextStyle labelGreen = TextStyle(
    fontFamily: _mono,
    fontSize: 12,
    color: AppColors.terminalGreen,
    letterSpacing: 0.5,
  );

  // ── Stats / Numbers ────────────────────────────────────
  static const TextStyle statNumber = TextStyle(
    fontFamily: _mono,
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: AppColors.terminalWhite,
    letterSpacing: -1,
  );

  static const TextStyle statLabel = TextStyle(
    fontFamily: _cairo,
    fontSize: 11,
    color: AppColors.terminalGray,
    letterSpacing: 0.3,
  );

  // ── Button Styles ──────────────────────────────────────
  static const TextStyle buttonPrimary = TextStyle(
    fontFamily: _cairo,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: Color(0xFF080B10),
    letterSpacing: 0.3,
  );

  static const TextStyle buttonSecondary = TextStyle(
    fontFamily: _cairo,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.terminalWhite,
  );

  // ── Chat Styles ────────────────────────────────────────
  static const TextStyle chatMessage = TextStyle(
    fontFamily: _cairo,
    fontSize: 14,
    color: AppColors.terminalWhite,
    height: 1.5,
  );

  static const TextStyle chatTime = TextStyle(
    fontFamily: _mono,
    fontSize: 10,
    color: AppColors.terminalDimGray,
    letterSpacing: 0.3,
  );

  static const TextStyle chatSender = TextStyle(
    fontFamily: _cairo,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.accentGreen,
  );

  // ── Input Style ───────────────────────────────────────
  static const TextStyle inputText = TextStyle(
    fontFamily: _cairo,
    fontSize: 14,
    color: AppColors.terminalWhite,
  );

  static const TextStyle inputHint = TextStyle(
    fontFamily: _cairo,
    fontSize: 14,
    color: AppColors.terminalDimGray,
  );

  static const TextStyle inputLabel = TextStyle(
    fontFamily: _mono,
    fontSize: 12,
    color: AppColors.terminalCyan,
    letterSpacing: 0.5,
  );
}
