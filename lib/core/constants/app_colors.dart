import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary palette
  static const Color primaryLight = Color(0xFF6C63FF);
  static const Color primaryDark = Color(0xFF8B83FF);

  // Priority colors
  static const Color priorityLow = Color(0xFF4CAF50);
  static const Color priorityMedium = Color(0xFFFFC107);
  static const Color priorityHigh = Color(0xFFFF9800);
  static const Color priorityUrgent = Color(0xFFF44336);

  // Category colors
  static const List<Color> categoryColors = [
    Color(0xFF6C63FF),
    Color(0xFF00BCD4),
    Color(0xFF4CAF50),
    Color(0xFFFF9800),
    Color(0xFF9C27B0),
    Color(0xFFE91E63),
    Color(0xFF3F51B5),
    Color(0xFF607D8B),
  ];

  // Gamification
  static const Color streakColor = Color(0xFFFF6B35);
  static const Color pointsColor = Color(0xFFFFD700);
  static const Color achievementColor = Color(0xFF8B83FF);

  static Color getPriorityColor(int priority) {
    switch (priority) {
      case 0:
        return priorityLow;
      case 1:
        return priorityMedium;
      case 2:
        return priorityHigh;
      case 3:
        return priorityUrgent;
      default:
        return priorityMedium;
    }
  }

  static Color getCategoryColor(int index) {
    return categoryColors[index % categoryColors.length];
  }
}
