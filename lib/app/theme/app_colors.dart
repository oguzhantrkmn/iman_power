import 'package:flutter/material.dart';

/// İmanPower Design System — Color Tokens
/// Premium dark luxury + spiritual calm aesthetic
class AppColors {
  AppColors._();

  // ── Primary Palette ──
  static const Color primaryEmerald = Color(0xFF1A8D6B);
  static const Color primaryEmeraldDark = Color(0xFF0D4F3C);
  static const Color primaryEmeraldLight = Color(0xFF2ABFA0);
  static const Color primaryTeal = Color(0xFF14B8A6);

  // ── Accent Gold ──
  static const Color accentGold = Color(0xFFE8C86A);
  static const Color accentGoldDark = Color(0xFFC9A84C);
  static const Color accentGoldLight = Color(0xFFF5E0A0);
  static const Color accentAmber = Color(0xFFD4A24E);

  // ── Surface / Background (Dark Theme) ──
  static const Color backgroundDark = Color(0xFF0A0E14);
  static const Color backgroundDarkAlt = Color(0xFF0F1520);
  static const Color surfaceDark = Color(0xFF141B24);
  static const Color surfaceCard = Color(0xFF1A2332);
  static const Color surfaceCardLight = Color(0xFF1F2B3D);
  static const Color surfaceElevated = Color(0xFF243044);

  // ── Surface / Background (Light Theme) ──
  static const Color backgroundLight = Color(0xFFF8F9FC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceCardLightTheme = Color(0xFFF0F2F7);

  // ── Navy ──
  static const Color navy = Color(0xFF0F1729);
  static const Color navyLight = Color(0xFF1C2A4A);
  static const Color navyAccent = Color(0xFF2D4A7A);

  // ── Text Colors ──
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textTertiary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF475569);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnGold = Color(0xFF1A1A1A);

  // ── Status Colors ──
  static const Color success = Color(0xFF2ECC71);
  static const Color successSoft = Color(0x332ECC71);
  static const Color warning = Color(0xFFF39C12);
  static const Color warningSoft = Color(0x33F39C12);
  static const Color error = Color(0xFFE74C3C);
  static const Color errorSoft = Color(0x33E74C3C);
  static const Color info = Color(0xFF3498DB);

  // ── Glass / Overlay ──
  static const Color glassWhite = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);
  static const Color overlay = Color(0x80000000);
  static const Color overlayLight = Color(0x40000000);

  // ── Time-of-Day Atmospheric Colors ──
  static const Color morningCool = Color(0xFF4ECDC4);
  static const Color morningFresh = Color(0xFF6DD5C8);
  static const Color noonBright = Color(0xFFE8C86A);
  static const Color afternoonWarm = Color(0xFFD4A24E);
  static const Color sunsetWarm = Color(0xFFF39C12);
  static const Color eveningDeep = Color(0xFFE67E22);
  static const Color eveningWarm = Color(0xFFCA6F1E);
  static const Color nightCalm = Color(0xFF1A2332);
  static const Color nightDeep = Color(0xFF0A0E14);

  // ── Divider & Border ──
  static const Color divider = Color(0xFF1E293B);
  static const Color border = Color(0xFF2D3A4F);
  static const Color borderLight = Color(0xFF3D4F6A);

  // ── Shimmer ──
  static const Color shimmerBase = Color(0xFF1A2332);
  static const Color shimmerHighlight = Color(0xFF243044);

  // ── Bottom Nav ──
  static const Color navActive = primaryEmerald;
  static const Color navInactive = Color(0xFF64748B);
  static const Color navBackground = Color(0xFF0D1117);
}
