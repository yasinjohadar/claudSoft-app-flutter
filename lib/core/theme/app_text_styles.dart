import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Text styles for the application using Cairo font
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _base(
    double size,
    FontWeight weight,
    Color color, {
    double height = 1.5,
  }) {
    return GoogleFonts.cairo(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
    );
  }

  // Display
  static TextStyle displayLarge = _base(
    32,
    FontWeight.w700,
    const Color(0xFF1A1A2E),
    height: 1.3,
  );
  static TextStyle displayMedium = _base(
    28,
    FontWeight.w700,
    const Color(0xFF1A1A2E),
    height: 1.3,
  );

  // Headings
  static TextStyle heading1 = _base(
    24,
    FontWeight.w700,
    const Color(0xFF1A1A2E),
    height: 1.3,
  );
  static TextStyle heading2 = _base(
    20,
    FontWeight.w700,
    const Color(0xFF1A1A2E),
    height: 1.3,
  );
  static TextStyle heading3 = _base(
    18,
    FontWeight.w600,
    const Color(0xFF1A1A2E),
    height: 1.4,
  );

  // Body
  static TextStyle bodyLarge = _base(
    16,
    FontWeight.w400,
    const Color(0xFF1A1A2E),
  );
  static TextStyle bodyMedium = _base(
    14,
    FontWeight.w400,
    const Color(0xFF6B7280),
  );
  static TextStyle bodySmall = _base(
    12,
    FontWeight.w400,
    const Color(0xFF9CA3AF),
  );

  // Button
  static TextStyle buttonLarge = _base(
    16,
    FontWeight.w700,
    const Color(0xFFFFFFFF),
    height: 1.4,
  );
  static TextStyle buttonMedium = _base(
    14,
    FontWeight.w600,
    const Color(0xFFFFFFFF),
    height: 1.4,
  );

  // Label
  static TextStyle labelLarge = _base(
    14,
    FontWeight.w600,
    const Color(0xFF1A1A2E),
    height: 1.4,
  );
  static TextStyle labelMedium = _base(
    12,
    FontWeight.w600,
    const Color(0xFF6B7280),
    height: 1.4,
  );

  // Caption
  static TextStyle caption = _base(
    11,
    FontWeight.w400,
    const Color(0xFF9CA3AF),
    height: 1.4,
  );
}
