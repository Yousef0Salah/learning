import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/entities.dart';

class TaskDetailPage extends StatelessWidget {
  final String taskId;
  const TaskDetailPage({super.key, required this.taskId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text('تفاصيل المهمة'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.terminalGray),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.bgSecondary, borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderDefault)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('تفاصيل المهمة #$taskId',
                style: AppTextStyles.h3),
              const SizedBox(height: 8),
              Text('سيتم تحميل التفاصيل بعد الربط بالـ API',
                style: AppTextStyles.bodyMedium),
              const SizedBox(height: 16),
              // Status buttons
              Wrap(spacing: 8, children: TaskStatus.values.map((s) {
                final color = _colorFor(s);
                return OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: color,
                    side: BorderSide(color: color.withOpacity(0.5)),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                  ),
                  child: Text(_labelFor(s),
                    style: AppTextStyles.bodySmall.copyWith(color: color)),
                );
              }).toList()),
            ]),
          ),
        ]),
      ),
    );
  }

  Color _colorFor(TaskStatus s) {
    switch (s) {
      case TaskStatus.todo:       return AppColors.terminalGray;
      case TaskStatus.inProgress: return AppColors.terminalCyan;
      case TaskStatus.done:       return AppColors.accentGreen;
      default:                    return AppColors.terminalGray;
    }
  }
  String _labelFor(TaskStatus s) {
    switch (s) {
      case TaskStatus.todo:       return 'قيد الانتظار';
      case TaskStatus.inProgress: return 'جارٍ';
      case TaskStatus.done:       return 'منتهية';
      default:                    return 'غير محدد';
    }
  }
}
