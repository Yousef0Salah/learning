// ═══════════════════════════════════════════════════════
//  Extensions — updated to match real backend enums
// ═══════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../../domain/entities/entities.dart';

// ── DateTime Extensions ───────────────────────────────
extension DateTimeExt on DateTime {
  String get timeAgo {
    final diff = DateTime.now().difference(this);
    if (diff.inSeconds < 60) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays == 1) return 'أمس';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} أيام';
    if (diff.inDays < 30) return 'منذ ${diff.inDays ~/ 7} أسابيع';
    return 'منذ ${diff.inDays ~/ 30} أشهر';
  }

  String get chatTime {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String get shortDate => '$day/$month/$year';

  bool get isToday {
    final n = DateTime.now();
    return year == n.year && month == n.month && day == n.day;
  }

  bool get isYesterday {
    final y = DateTime.now().subtract(const Duration(days: 1));
    return year == y.year && month == y.month && day == y.day;
  }

  String get messageGroupLabel {
    if (isToday) return 'اليوم';
    if (isYesterday) return 'أمس';
    return shortDate;
  }
}

// ── String Extensions ─────────────────────────────────
extension StringExt on String {
  String get initials {
    final parts = trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return isNotEmpty ? this[0].toUpperCase() : '?';
  }

  bool get isValidEmail =>
      RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
          .hasMatch(this);

  bool get isValidPassword => length >= 6;
}

// ── TaskStatus — matches TODO|IN_PROGRESS|REVIEW|DONE ─
extension TaskStatusExt on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.todo:
        return 'قيد الانتظار';
      case TaskStatus.inProgress:
        return 'جارٍ التنفيذ';
      case TaskStatus.review:
        return 'مراجعة';
      case TaskStatus.done:
        return 'منتهية';
    }
  }

  String get backendKey {
    switch (this) {
      case TaskStatus.todo:
        return 'TODO';
      case TaskStatus.inProgress:
        return 'IN_PROGRESS';
      case TaskStatus.review:
        return 'REVIEW';
      case TaskStatus.done:
        return 'DONE';
    }
  }

  Color get color {
    switch (this) {
      case TaskStatus.todo:
        return AppColors.terminalGray;
      case TaskStatus.inProgress:
        return AppColors.terminalCyan;
      case TaskStatus.review:
        return AppColors.primary;
      case TaskStatus.done:
        return AppColors.accentGreen;
    }
  }

  IconData get icon {
    switch (this) {
      case TaskStatus.todo:
        return Icons.radio_button_unchecked;
      case TaskStatus.inProgress:
        return Icons.timelapse_outlined;
      case TaskStatus.review:
        return Icons.rate_review_outlined;
      case TaskStatus.done:
        return Icons.check_circle_outline;
    }
  }
}

// ── TaskPriority ──────────────────────────────────────
extension TaskPriorityExt on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'منخفض';
      case TaskPriority.medium:
        return 'متوسط';
      case TaskPriority.high:
        return 'عالي';
      case TaskPriority.urgent:
        return 'عاجل';
    }
  }

  Color get color {
    switch (this) {
      case TaskPriority.low:
        return AppColors.terminalGray;
      case TaskPriority.medium:
        return AppColors.primary;
      case TaskPriority.high:
        return AppColors.accentOrange;
      case TaskPriority.urgent:
        return AppColors.accentRed;
    }
  }
}

// ── NotificationType ──────────────────────────────────
extension NotificationTypeExt on NotificationType {
  String get label {
    switch (this) {
      case NotificationType.task:
        return 'مهمة';
      case NotificationType.team:
        return 'فريق';
      case NotificationType.message:
        return 'رسالة';
      case NotificationType.system:
        return 'النظام';
      case NotificationType.progress:
        return 'تقدم';
    }
  }

  IconData get icon {
    switch (this) {
      case NotificationType.task:
        return Icons.task_alt_outlined;
      case NotificationType.team:
        return Icons.group_outlined;
      case NotificationType.message:
        return Icons.chat_bubble_outline;
      case NotificationType.system:
        return Icons.info_outline;
      case NotificationType.progress:
        return Icons.hourglass_empty;
    }
  }

  Color get color {
    switch (this) {
      case NotificationType.task:
        return AppColors.primary;
      case NotificationType.team:
        return AppColors.accentGreen;
      case NotificationType.message:
        return AppColors.terminalCyan;
      case NotificationType.system:
        return AppColors.terminalGray;
      case NotificationType.progress:
        return AppColors.accentOrange;
    }
  }
}

// ── BuildContext Helpers ──────────────────────────────
extension ContextExt on BuildContext {
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;

  void showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? AppColors.accentRed : AppColors.accentGreen,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ));
  }
}
