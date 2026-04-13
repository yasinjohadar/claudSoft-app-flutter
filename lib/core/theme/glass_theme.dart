import 'package:flutter/material.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';

/// Centralized Glassmorphism color provider.
/// Returns proper glass colors based on current theme brightness (light/dark).
/// Use `GlassTheme.of(context)` to get the correct instance.
class GlassTheme {
  final bool isDark;

  const GlassTheme._({required this.isDark});

  /// Factory: get a GlassTheme from BuildContext
  static GlassTheme of(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return GlassTheme._(isDark: brightness == Brightness.dark);
  }

  // ── Background Gradient ──────────────────────────────────────────
  List<Color> get scaffoldGradient => isDark
      ? const [
          Color(0xFF040814),
          Color(0xFF07101D),
          Color(0xFF0B1528),
          Color(0xFF040814),
        ]
      : const [
          Color(0xFFFDFBF7),
          Color(0xFFE8F1FA),
          Color(0xFFF0F7FF), // Neutral blueish white instead of orange-tinted
          Color(0xFFFDFBF7),
        ];

  List<double> get scaffoldGradientStops => const [0.0, 0.4, 0.7, 1.0];

  // ── Glass Card Surface ───────────────────────────────────────────
  /// Standard glass card background
  Color get cardColor => isDark
      ? const Color(0xFF0F172A).withValues(alpha: 0.4) // Darker navy base for cards
      : Colors.white.withValues(alpha: 0.5);

  /// Elevated/stronger glass card
  Color get cardColorStrong => isDark
      ? const Color(0xFF0F172A).withValues(alpha: 0.6) // Stronger dark navy
      : Colors.white.withValues(alpha: 0.6);

  /// Subtle glass card (for inner containers)
  Color get cardColorSubtle => isDark
      ? Colors.white.withValues(alpha: 0.02)
      : Colors.white.withValues(alpha: 0.4);

  // ── Glass Borders ────────────────────────────────────────────────
  Color get borderColor => isDark
      ? Colors.white.withValues(alpha: 0.08)
      : Colors.white;

  Color get borderColorSubtle => isDark
      ? Colors.white.withValues(alpha: 0.04)
      : Colors.white.withValues(alpha: 0.8);

  // ── AppBar ───────────────────────────────────────────────────────
  Color get appBarColor => isDark
      ? Colors.white.withValues(alpha: 0.03)
      : Colors.white.withValues(alpha: 0.4);

  // ── Orb Colors (Background Circles) ──────────────────────────────
  Color get orbBlue => isDark
      ? const Color(0xFF0253A6).withValues(alpha: 0.10)
      : const Color(0xFF1B5E9E).withValues(alpha: 0.15);

  Color get orbOrange => isDark
      ? const Color(0xFFF39221).withValues(alpha: 0.05)
      : const Color(0xFFF7931E).withValues(alpha: 0.03); // Much subtler in light mode

  // ── Text Colors ──────────────────────────────────────────────────
  Color get textPrimary => isDark
      ? const Color(0xFFF8FAFC)
      : const Color(0xFF144A7E); // AppColors.primaryBlueDark

  Color get textSecondary => isDark
      ? const Color(0xFF94A3B8)
      : const Color(0xFF144A7E).withValues(alpha: 0.7);

  Color get textHint => isDark
      ? const Color(0xFF64748B)
      : const Color(0xFF9CA3AF);

  Color get textOnCard => isDark
      ? const Color(0xFFE2E8F0)
      : const Color(0xFF144A7E);

  // ── Capsule/Pill Background ──────────────────────────────────────
  Color capsuleColor(Color accent) => isDark
      ? accent.withValues(alpha: 0.15)
      : accent.withValues(alpha: 0.1);

  Color capsuleBorder(Color accent) => isDark
      ? accent.withValues(alpha: 0.25)
      : accent.withValues(alpha: 0.2);

  Color get capsuleText => isDark
      ? const Color(0xFFE2E8F0)
      : const Color(0xFF1B5E9E);

  // ── Shadows ──────────────────────────────────────────────────────
  Color get shadowColor => isDark
      ? Colors.black.withValues(alpha: 0.4)
      : Colors.black.withValues(alpha: 0.06);

  Color get shadowColorStrong => isDark
      ? Colors.black.withValues(alpha: 0.6)
      : Colors.black.withValues(alpha: 0.1);

  // ── Badge/Progress Colors ────────────────────────────────────────
  Color get badgeBackground => isDark
      ? Colors.white.withValues(alpha: 0.08)
      : Colors.white.withValues(alpha: 0.9);

  // ── Drawer ───────────────────────────────────────────────────────
  Color get drawerBackground => isDark
      ? const Color(0xFF040814).withValues(alpha: 0.90)
      : Colors.white.withValues(alpha: 0.6);

  Color get drawerHeaderBackground => isDark
      ? Colors.white.withValues(alpha: 0.03)
      : Colors.white.withValues(alpha: 0.5);

  Color get drawerStatsBackground => isDark
      ? Colors.white.withValues(alpha: 0.05)
      : Colors.white.withValues(alpha: 0.7);

  // ── Backdrop Filter Overlay ──────────────────────────────────────
  Color get backdropOverlay => isDark
      ? Colors.transparent
      : Colors.white.withValues(alpha: 0.1);

  // ── Divider ──────────────────────────────────────────────────────
  Color get dividerColor => isDark
      ? Colors.white.withValues(alpha: 0.05)
      : Colors.grey.withValues(alpha: 0.2);

  // ── Icon circle backgrounds ──────────────────────────────────────
  Color get iconCircleBackground => isDark
      ? Colors.white.withValues(alpha: 0.05)
      : Colors.white;

  // ── Logo container ───────────────────────────────────────────────
  Color get logoContainerColor => isDark
      ? Colors.white.withValues(alpha: 0.03) // Minimal white for logo in dark mode
      : Colors.white;

  // ── Search bar ───────────────────────────────────────────────────
  Color get searchBarHintColor => isDark
      ? Colors.white.withValues(alpha: 0.35)
      : const Color(0xFF144A7E).withValues(alpha: 0.5);

  // ── Empty state ──────────────────────────────────────────────────
  Color get emptyStateIcon => isDark
      ? Colors.white.withValues(alpha: 0.1)
      : const Color(0xFF9CA3AF).withValues(alpha: 0.5);

  Color get emptyStateText => isDark
      ? const Color(0xFF64748B)
      : const Color(0xFF9CA3AF);

  // ── Stat value colors (they stay vivid in both modes) ────────────
  Color get statDividerStart => isDark
      ? Colors.white.withValues(alpha: 0.0)
      : const Color(0xFF1B5E9E).withValues(alpha: 0.0);

  Color get statDividerMiddle => isDark
      ? Colors.white.withValues(alpha: 0.1)
      : const Color(0xFF1B5E9E).withValues(alpha: 0.2);

  // ── Bottom nav / enrollment bar ──────────────────────────────────
  Color get bottomBarColor => isDark
      ? Colors.white.withValues(alpha: 0.04)
      : Colors.white.withValues(alpha: 0.6);

  // ── Brand Colors ──────────────────────────────────────────────────
  Color get primaryBlue => isDark
      ? const Color(0xFF3A8FD9) // Lighter blue for dark mode visibility
      : AppColors.primaryBlue;

  Color get surfaceBackground => isDark
      ? AppColors.darkSurfaceBackground
      : AppColors.surfaceBackground;
}
