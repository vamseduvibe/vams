import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFFBF4080); // Primary magenta
  static const Color primaryDark = Color(0xFFC51571); // Primary dark magenta
  static const Color primaryLight = Color(0xFFF3D4E6); // Light magenta tint

  // Secondary Colors
  static const Color secondary = Color(0xFF4A90E2); // Accent blue

  // Status Colors
  static const Color success = Color(0xFF4CAF50); // Green
  static const Color warning = Color(0xFFFF9800); // Orange
  static const Color error = Color(0xFFF44336); // Red

  // Background Colors
  static const Color background = Color(0xFFF5F5F5); // Light gray background
  static const Color surface = Color(0xFFFFFFFF); // White surface

  // Text Colors
  static const Color textPrimary = Color(0xFF212121); // Dark gray text
  static const Color textSecondary = Color(0xFF757575); // Medium gray text
  static const Color textHint = Color(0xFFBDBDBD); // Light gray hint text

  // Border & Divider Colors
  static const Color divider = Color(0xFFE0E0E0); // Light gray divider

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFBF4080), Color(0xFFC51571)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient lightGradient = LinearGradient(
    colors: [Color(0xFFF3D4E6), Color(0xFFF8E8F0)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFF5F5F5), Color(0xFFFFFFFF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
