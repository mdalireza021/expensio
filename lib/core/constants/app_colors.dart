import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF6366F1); // Indigo
  static const Color primaryDark = Color(0xFF4F46E5);
  static const Color secondary = Color(0xFF10B981); // Emerald Green
  static const Color accent = Color(0xFFF59E0B); // Amber / Warning

  // Neutral Colors - Light Mode
  static const Color bgLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);

  // Neutral Colors - Dark Mode
  static const Color bgDark = Color(0xFF090D16);
  static const Color surfaceDark = Color(0xFF121824);
  static const Color borderDark = Color(0xFF1E293B);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);

  // Feedback Colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Category Colors (For charts and icons)
  static const List<Color> categoryColors = [
    Color(0xFFEF4444), // Red (Food)
    Color(0xFF3B82F6), // Blue (Transport)
    Color(0xFF10B981), // Green (Shopping)
    Color(0xFFF59E0B), // Amber (Medical)
    Color(0xFF8B5CF6), // Purple (Entertainment)
    Color(0xFFEC4899), // Pink (Bills)
    Color(0xFF06B6D4), // Cyan (Education)
    Color(0xFFF97316), // Orange (Travel)
    Color(0xFF14B8A6), // Teal (Salary)
    Color(0xFF6366F1), // Indigo (Investment)
    Color(0xFF64748B), // Slate (Other)
  ];
}
