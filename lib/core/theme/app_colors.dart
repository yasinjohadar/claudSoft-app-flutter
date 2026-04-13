import 'package:flutter/material.dart';

/// App color palette based on Cloud Soft branding
class AppColors {
  AppColors._();

  // Primary Blue
  static const Color primaryBlue = Color(0xFF1B5E9E);
  static const Color primaryBlueDark = Color(0xFF144A7E);
  static const Color primaryBlueLight = Color(0xFF2E7BC4);

  // Secondary Blue
  static const Color secondaryBlue = Color(0xFF3A8FD9);
  static const Color secondaryBlueLight = Color(0xFF6BB3E8);
  static const Color accentBlue = Color(0xFFE8F1FA);

  // Accent Orange
  static const Color accentOrange = Color(0xFFF7931E);
  static const Color accentOrangeDark = Color(0xFFE07F0A);
  static const Color accentOrangeLight = Color(0xFFFFB74D);

  // Backgrounds
  static const Color background = Color(0xFFF5F7FA);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color surfaceBackground = Color(0xFFE8F1FA);

  // Dark Theme Colors (Deep Navy Glassmorphism)
  static const Color darkBackground = Color(0xFF040814); // Deepest navy, almost black
  static const Color darkCardBackground = Color(0xFF0B1528); // Slightly lighter navy for cards
  static const Color darkSurfaceBackground = Color(0xFF0E1A30); // For elevated surfaces
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkTextHint = Color(0xFF64748B);
  static const Color darkBorderColor = Color(0xFF1E293B); // Subtle border
  static const Color darkDividerColor = Color(0xFF0F172A);
  static const Color darkAccentBlue = Color(0xFF1E3A8A); // Deep blue accent

  // Text Colors
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint = Color(0xFF9CA3AF);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  // Border & Divider
  static const Color borderColor = Color(0xFFE5E7EB);
  static const Color dividerColor = Color(0xFFF3F4F6);

  // Gradient
  static const List<Color> primaryGradient = [primaryBlue, secondaryBlue];

  static const List<Color> orangeGradient = [accentOrange, accentOrangeLight];
}
