import 'package:flutter/material.dart';

abstract final class AppColors {
  // Background & Surface (Dark Green Theme)
  static const Color background = Color(0xFF0A1D16);
  static const Color surface = Color(0xFF122C22);
  static const Color surfaceLight = Color(0xFF193B2E);
  static const Color border = Color(0xFF234D3C);

  // Brand Accent
  static const Color primary = Color(0xFF22C55E);
  static const Color primaryDark = Color(0xFF16A34A);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9AB8AA);
  static const Color textMuted = Color(0xFF6B8F7E);

  // Status Colors
  static const Color statusPending = Color(0xFFF59E0B);
  static const Color statusVerified = Color(0xFF38BDF8);
  static const Color statusInProgress = Color(0xFF60A5FA);
  static const Color statusResolved = Color(0xFF22C55E);

  // Priority Colors
  static const Color priorityLow = Color(0xFF34D399);
  static const Color priorityMedium = Color(0xFFFBBF24);
  static const Color priorityHigh = Color(0xFFF97316);
  static const Color priorityCritical = Color(0xFFEF4444);

  static Color forStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return statusPending;
      case 'verified':
        return statusVerified;
      case 'in progress':
        return statusInProgress;
      case 'resolved':
        return statusResolved;
      default:
        return textSecondary;
    }
  }

  static Color forPriority(String priority) {
    switch (priority.toLowerCase()) {
      case 'low':
        return priorityLow;
      case 'medium':
        return priorityMedium;
      case 'high':
        return priorityHigh;
      case 'critical':
        return priorityCritical;
      default:
        return textSecondary;
    }
  }
}
