import 'package:flutter/material.dart';

/// ═══════════════════════════════════════════════════════
///  LearningGuided — Color System
///  Matches the website's sci-fi / terminal dark aesthetic
/// ═══════════════════════════════════════════════════════

class AppColors {
  AppColors._();

  // ── Backgrounds ────────────────────────────────────────
  static const Color bgPrimary    = Color(0xFF080B10); // deep space black
  static const Color bgSecondary  = Color(0xFF0D1117); // card background
  static const Color bgTertiary   = Color(0xFF161B22); // elevated surface
  static const Color bgOverlay    = Color(0xFF1C2333); // modal / sheet

  // ── Primary (Yellow/Gold) ──────────────────────────────
  static const Color primary      = Color(0xFFF5C518); // main yellow
  static const Color primaryDark  = Color(0xFFD4A800); // pressed state
  static const Color primaryGlow  = Color(0x33F5C518); // glow / shadow

  // ── Accent Green ──────────────────────────────────────
  static const Color accentGreen  = Color(0xFF00C896); // success / online
  static const Color accentGreenDim = Color(0xFF00875F);

  // ── Accent Red / Orange ────────────────────────────────
  static const Color accentRed    = Color(0xFFFF4757); // error / streak lost
  static const Color accentOrange = Color(0xFFFF6B35); // fire streak

  // ── Terminal Text Colors ───────────────────────────────
  static const Color terminalGreen  = Color(0xFF4AF626); // [DONE] status
  static const Color terminalYellow = Color(0xFFFFE566); // [SYNC] status
  static const Color terminalCyan   = Color(0xFF7FDBFF); // [AUTH] status
  static const Color terminalWhite  = Color(0xFFE6EDF3); // primary text
  static const Color terminalGray   = Color(0xFF7D8590); // secondary text
  static const Color terminalDimGray = Color(0xFF3D444D); // disabled / border

  // ── 3D Object Colors (matching website spheres) ────────
  static const Color obj3DBlue    = Color(0xFF4A90D9); // torus ring
  static const Color obj3DPurple  = Color(0xFF9B59B6); // small sphere
  static const Color obj3DGold    = Color(0xFFD4A017); // gold coins
  static const Color obj3DCyan    = Color(0xFF1ABC9C); // diamond

  // ── Borders ────────────────────────────────────────────
  static const Color borderDefault = Color(0xFF21262D);
  static const Color borderFocus   = Color(0xFF388BFD);
  static const Color borderGlow    = Color(0x55F5C518);

  // ── Status Colors ─────────────────────────────────────
  static const Color statusOnline  = Color(0xFF00C896);
  static const Color statusOffline = Color(0xFF7D8590);
  static const Color statusBusy    = Color(0xFFFF6B35);

  // ── Chat Colors ───────────────────────────────────────
  static const Color chatBubbleSent     = Color(0xFF1F3A2A);
  static const Color chatBubbleReceived = Color(0xFF161B22);

  // ── Task Status Colors ────────────────────────────────
  static const Color taskTodo       = Color(0xFF7D8590);
  static const Color taskInProgress = Color(0xFF388BFD);
  static const Color taskDone       = Color(0xFF00C896);
  static const Color taskOverdue    = Color(0xFFFF4757);

  // ── Gradient Presets ──────────────────────────────────
  static const LinearGradient profileHeaderGradient = LinearGradient(
    colors: [Color(0xFF0D2137), Color(0xFF0A2E1F), Color(0xFF080B10)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primaryButtonGradient = LinearGradient(
    colors: [Color(0xFFF5C518), Color(0xFFD4A800)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const RadialGradient glowGradient = RadialGradient(
    colors: [Color(0x44F5C518), Color(0x00F5C518)],
    radius: 1.0,
  );
}
