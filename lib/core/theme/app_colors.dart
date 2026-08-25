import 'package:flutter/material.dart';

/// Raw color tokens only — no ThemeData, no Material wiring. Kept separate
/// from app_theme.dart so brand colors can be referenced directly in a
/// widget (e.g. a specific status badge) without pulling in theme logic.
class AppColors {
  AppColors._();

  // Brand
  static const Color seed = Color(0xFF3B5BFD);
  static const Color seedDark = Color(0xFF7B93FF);

  // Status — shared meaning across Attendance, Tasks, Assets, Expenses,
  // Leave, Payroll: green = good/complete, orange = pending/in-progress,
  // blue = informational/assigned, red = rejected/blocked, grey = neutral.
  static const Color success = Color(0xFF2E7D32);
  static const Color successContainer = Color(0xFFE8F5E9);
  static const Color warning = Color(0xFFEF6C00);
  static const Color warningContainer = Color(0xFFFFF3E0);
  static const Color info = Color(0xFF1565C0);
  static const Color infoContainer = Color(0xFFE3F2FD);
  static const Color danger = Color(0xFFC62828);
  static const Color dangerContainer = Color(0xFFFFEBEE);
  static const Color neutral = Color(0xFF757575);
  static const Color neutralContainer = Color(0xFFEEEEEE);

  /// Maps a backend status string to a foreground color. Used by StatusChip
  /// and StatusAvatar in shared_widgets.dart so every screen agrees on what
  /// "pending" or "approved" looks like.
  static Color forStatus(String status) {
    switch (status) {
      case 'active':
      case 'done':
      case 'available':
      case 'approved':
      case 'reimbursed':
      case 'present':
      case 'paid':
        return success;
      case 'invited':
      case 'in_progress':
      case 'pending':
      case 'under_repair':
      case 'draft':
        return warning;
      case 'assigned':
      case 'processed':
        return info;
      case 'rejected':
      case 'terminated':
      case 'retired':
      case 'suspended':
        return danger;
      default:
        return neutral;
    }
  }

  /// Softer background variant for chips/badges — pairs with [forStatus].
  static Color containerForStatus(String status) {
    switch (status) {
      case 'active':
      case 'done':
      case 'available':
      case 'approved':
      case 'reimbursed':
      case 'present':
      case 'paid':
        return successContainer;
      case 'invited':
      case 'in_progress':
      case 'pending':
      case 'under_repair':
      case 'draft':
        return warningContainer;
      case 'assigned':
      case 'processed':
        return infoContainer;
      case 'rejected':
      case 'terminated':
      case 'retired':
      case 'suspended':
        return dangerContainer;
      default:
        return neutralContainer;
    }
  }
}