import 'package:flutter/material.dart';

class AppColors {
  // Light Theme Colors
  static const Color lightBg = Color(0xFFF8FAFC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightPrimary = Color(0xFF4F46E5); // Indigo
  static const Color lightSecondary = Color(0xFF06B6D4); // Cyan
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightBorder = Color(0xFFE2E8F0);

  // Dark Theme Colors
  static const Color darkBg = Color(0xFF0F172A);
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkPrimary = Color(0xFF6366F1);
  static const Color darkSecondary = Color(0xFF22D3EE);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF334155);

  // Special Neon / Aurora Theme Colors (Cyberpunk Midnight)
  static const Color neonBg = Color(0xFF070913);
  static const Color neonCard = Color(0xFF121629);
  static const Color neonPrimary = Color(0xFF8B5CF6); // Electric Purple
  static const Color neonSecondary = Color(0xFF06B6D4); // Cyan
  static const Color neonAccent = Color(0xFFEC4899); // Neon Pink
  static const Color neonTextPrimary = Color(0xFFF1F5F9);
  static const Color neonTextSecondary = Color(0xFFA5B4FC);
  static const Color neonBorder = Color(0xFF2E1065);

  // Priority Colors
  static const Color priorityCritical = Color(0xFFEF4444); // Red
  static const Color priorityHigh = Color(0xFFF97316); // Orange
  static const Color priorityMedium = Color(0xFF3B82F6); // Blue
  static const Color priorityLow = Color(0xFF10B981); // Emerald
  static const Color priorityNone = Color(0xFF94A3B8); // Slate

  // Status Colors
  static const Color statusNotStarted = Color(0xFF64748B);
  static const Color statusInProgress = Color(0xFF3B82F6);
  static const Color statusOnHold = Color(0xFFF59E0B);
  static const Color statusCompleted = Color(0xFF10B981);
  static const Color statusCancelled = Color(0xFFEF4444);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF4F46E5), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient neonGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFFEC4899), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGlassGradient = LinearGradient(
    colors: [
      Color(0x20FFFFFF),
      Color(0x05FFFFFF),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
