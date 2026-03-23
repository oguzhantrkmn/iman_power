import 'package:flutter/material.dart';
import 'app_colors.dart';

/// İmanPower Design System — Gradient Definitions
/// Spiritual, premium gradient presets for different times of day and UI states
class AppGradients {
  AppGradients._();

  // ── Primary Gradients ──
  static const LinearGradient primaryEmerald = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.primaryEmeraldDark,
      AppColors.primaryEmerald,
      AppColors.primaryTeal,
    ],
  );

  static const LinearGradient primarySubtle = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0D3D2E),
      Color(0xFF0F2A22),
    ],
  );

  // ── Gold Accent ──
  static const LinearGradient goldAccent = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.accentGoldDark,
      AppColors.accentGold,
      AppColors.accentGoldLight,
    ],
  );

  static const LinearGradient goldSubtle = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x33C9A84C),
      Color(0x00C9A84C),
    ],
  );

  // ── Time-of-Day Atmospheres ──
  static const LinearGradient morning = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0D2B3E),
      Color(0xFF0F3D3A),
      Color(0xFF145C4A),
    ],
  );

  static const LinearGradient noon = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF1A3320),
      Color(0xFF1A4430),
      Color(0xFF1A5540),
    ],
  );

  static const LinearGradient afternoon = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF2A2010),
      Color(0xFF3A2A14),
      Color(0xFF1A2332),
    ],
  );

  static const LinearGradient evening = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF2A1A10),
      Color(0xFF1A1210),
      Color(0xFF0A0E14),
    ],
  );

  static const LinearGradient night = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0F1729),
      Color(0xFF0A0E14),
      Color(0xFF060A10),
    ],
  );

  // ── Surface Gradients ──
  static const LinearGradient cardDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1A2332),
      Color(0xFF141B24),
    ],
  );

  static const LinearGradient surfaceOverlay = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x00000000),
      Color(0xCC0A0E14),
    ],
  );

  static const LinearGradient glassEffect = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x1AFFFFFF),
      Color(0x0DFFFFFF),
    ],
  );

  // ── Hero Prayer Card Gradients ──
  static const LinearGradient heroPrayerCard = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0D4F3C),
      Color(0xFF0F3D3A),
      Color(0xFF1C2A4A),
    ],
  );

  static const RadialGradient heroGlow = RadialGradient(
    center: Alignment.center,
    radius: 1.0,
    colors: [
      Color(0x401A8D6B),
      Color(0x001A8D6B),
    ],
  );

  static const LinearGradient dhikrBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0F1729),
      Color(0xFF1A3320),
      Color(0xFF060A10),
    ],
  );

  /// Returns the appropriate atmospheric gradient based on current time of day
  static LinearGradient getAtmosphericGradient(DateTime dateTime) {
    final hour = dateTime.hour;

    if (hour >= 4 && hour < 7) return morning;
    if (hour >= 7 && hour < 12) return noon;
    if (hour >= 12 && hour < 16) return afternoon;
    if (hour >= 16 && hour < 19) return evening;
    return night;
  }
}
