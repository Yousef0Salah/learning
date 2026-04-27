// ═══════════════════════════════════════════════════════
//  Tasks Page — Kanban: TODO → IN_PROGRESS → REVIEW → DONE
//  Leader: can create + delete tasks
//  Members: can change status only
// ═══════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/extensions.dart';
import '../../../domain/entities/entities.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/task/task_bloc.dart';

class TasksPage extends StatefulWidget {
  final String teamId;
  const TasksPage({super.key, required this.teamId});
  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // 4 kanban columns matching backend
  final _tabs = const [
    ('الكل',        null),
    ('انتظار',      TaskStatus.todo),
    ('جارٍ',        TaskStatus.inProgress),
    ('مراجعة',      TaskStatus.review),
    ('منتهية',      TaskStatus.done),
  ];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
    context.read<TaskBloc>().add(TaskLoadRequested(widget.teamId));
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  bool _isLeader(BuildContext ctx) {
    final s = ctx.read<AuthBloc>().state;
    return s is AuthAuthenticated && s.user.role == 'leader';
  }

  String? _currentUserId(BuildContext ctx) {
    final s = ctx.read<AuthBloc>().state;
    return s is AuthAuthenticated ? s.user.id : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.bgSecondary,
        title: Row(children: [
          const Text('المهام'),
          const SizedBox(width: 8),
          BlocBuilder<TaskBloc, TaskState>(
            builder: (_, state) {
              if (state is! TaskLoaded) return const SizedBox.shrink();
              final overdueCount = state.overdueTasks.length;
              if (overdueCount == 0) return const SizedBox.shrink();
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accentRed.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.accentRed.withOpacity(0.4)),
                ),
                child: Text('$overdueCount متأخرة',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.accentRed, fontSize: 11)),
              );
            },
          ),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined, color: AppColors.terminalGray),
            onPressed: () => context.read<TaskBloc>().add(TaskRefreshed(widget.teamId)),
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.terminalGray,
          indicatorColor: AppColors.primary,
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 13),
          onTap: (i) => context.read<TaskBloc>()
              .add(TaskFilterChanged(_tabs[i].$2)),
          tabs: _tabs.map((t) => Tab(text: t.$1)).toList(),
        ),
      ),
      floatingActionButton: BlocBuilder<TaskBloc, TaskState>(
        builder: (ctx, state) {
          if (!_isLeader(ctx)) return const SizedBox.shrink();
          final isLoading = state is TaskLoaded && state.isOperating;
          return FloatingActionButton.extended(
            backgroundColor: isLoading ? AppColors.bgTertiary : AppColors.primary,
            foregroundColor: AppColors.bgPrimary,
            onPressed: isLoading ? null : () => _showAddTaskSheet(ctx),
            icon: isLoading
                ? const SizedBox(width: 18, height: 18,
                    child: CircularProgressIndicator(color: AppColors.bgPrimary, strokeWidth: 2))
                : const Icon(Icons.add),
            label: Text('مهمة جديدة',
                style: AppTextStyles.buttonPrimary.copyWith(fontSize: 13)),
          );
        },
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (ctx, state) {
          if (state is TaskLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (state is TaskError) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.error_outline, color: AppColors.accentRed, size: 40),
              const SizedBox(height: 12),
              Text(state.message, style: AppTextStyles.bodyMedium),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => ctx.read<TaskBloc>().add(TaskLoadRequested(widget.teamId)),
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة المحاولة'),
              ),
            ]));
          }
          if (state is TaskLoaded) {
            final tasks = state.filteredTasks;
            if (tasks.isEmpty) return _buildEmpty(ctx);
            return RefreshIndicator(
              color: AppColors.primary,
              backgroundColor: AppColors.bgSecondary,
              onRefresh: () async =>
                  ctx.read<TaskBloc>().add(TaskRefreshed(widget.teamId)),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                itemCount: tasks.length,
                itemBuilder: (_, i) => _TaskCard(
                  task: tasks[i],
                  isLeader: _isLeader(ctx),
                  currentUserId: _currentUserId(ctx) ?? '',
                  teamId: widget.teamId,
                  onStatusChange: (s) => ctx.read<TaskBloc>()
                      .add(TaskStatusChanged(taskId: tasks[i].id, newStatus: s)),
                  onDelete: () => ctx.read<TaskBloc>()
                      .add(TaskDeleted(teamId: widget.teamId, taskId: tasks[i].id)),
                ),
              ),
            );
          }
          return _buildEmpty(ctx);
        },
      ),
    );
  }

  Widget _buildEmpty(BuildContext ctx) => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.bgSecondary, shape: BoxShape.circle,
          border: Border.all(color: AppColors.borderDefault)),
        child: const Icon(Icons.task_alt, color: AppColors.terminalGray, size: 40)),
      const SizedBox(height: 16),
      Text('لا توجد مهام', style: AppTextStyles.bodyMedium),
      if (_isLeader(ctx)) ...[
        const SizedBox(height: 4),
        Text('اضغط + لإضافة أول مهمة للفريق', style: AppTextStyles.bodySmall),
      ],
    ]),
  );

  void _showAddTaskSheet(BuildContext context) {
    final titleCtrl = TextEditingController();
    final descCtrl  = TextEditingController();
    var priority = TaskPriority.medium;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.bgOverlay,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppColors.borderDefault)),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.only(
            left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('مهمة جديدة', style: AppTextStyles.h3),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(ctx)),
            ]),
            const SizedBox(height: 12),
            // Title
            _buildInput(titleCtrl, 'عنوان المهمة *', maxLines: 1),
            const SizedBox(height: 10),
            // Description
            _buildInput(descCtrl, 'الوصف (اختياري)', maxLines: 3),
            const SizedBox(height: 14),
            // Priority
            Text('// PRIORITY', style: AppTextStyles.inputLabel),
            const SizedBox(height: 8),
            Row(children: TaskPriority.values.map((p) {
              final isSelected = p == priority;
              return Expanded(child: Padding(
                padding: const EdgeInsets.only(left: 6),
                child: GestureDetector(
                  onTap: () => setS(() => priority = p),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? p.color.withOpacity(0.15)
                          : AppColors.bgTertiary,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? p.color : AppColors.borderDefault,
                        width: isSelected ? 1.5 : 1)),
                    child: Text(p.label,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: isSelected ? p.color : AppColors.terminalGray,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400)),
                  ),
                ),
              ));
            }).toList()),
            const SizedBox(height: 20),
            // Submit
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: () {
                  if (titleCtrl.text.trim().isEmpty) return;
                  context.read<TaskBloc>().add(TaskCreated(
                    teamId: widget.teamId,
                    title: titleCtrl.text.trim(),
                    description: descCtrl.text.isEmpty ? null : descCtrl.text.trim(),
                    assigneeIds: [], // TODO: member picker
                    priority: priority,
                  ));
                  Navigator.pop(ctx);
                },
                child: const Text('إضافة المهمة'),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildInput(TextEditingController ctrl, String hint, {int maxLines = 1}) {
    return TextField(
      controller: ctrl,
      maxLines: maxLines,
      style: AppTextStyles.inputText,
      decoration: InputDecoration(
        hintText: hint, hintStyle: AppTextStyles.inputHint,
        filled: true, fillColor: AppColors.bgTertiary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.borderDefault)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.borderDefault)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
      ),
    );
  }
}

// ── Task Card ─────────────────────────────────────────
class _TaskCard extends StatelessWidget {
  final TaskEntity task;
  final bool isLeader;
  final String currentUserId;
  final String teamId;
  final ValueChanged<TaskStatus> onStatusChange;
  final VoidCallback onDelete;

  const _TaskCard({
    required this.task,
    required this.isLeader,
    required this.currentUserId,
    required this.teamId,
    required this.onStatusChange,
    required this.onDelete,
  });


  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: task.status.color, width: 3)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showStatusSheet(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // ── Header row ────────────────────────────
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Text(task.title,
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    decoration: task.status == TaskStatus.done
                        ? TextDecoration.lineThrough : null,
                    color: task.status == TaskStatus.done
                        ? AppColors.terminalGray : AppColors.terminalWhite)),
              ),
              const SizedBox(width: 8),
              // Status chip
              _StatusChip(status: task.status),
            ]),

            // ── Description ───────────────────────────
            if (task.description != null && task.description!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(task.description!,
                style: AppTextStyles.bodySmall,
                maxLines: 2, overflow: TextOverflow.ellipsis),
            ],

            const SizedBox(height: 10),

            // ── Footer row ────────────────────────────
            Row(children: [
              // Assignees avatars
              if (task.assigneeNames.isNotEmpty) ...[
                SizedBox(
                  width: task.assigneeNames.length * 20.0 + 8,
                  height: 22,
                  child: Stack(
                    children: task.assigneeNames.take(3).toList().asMap().entries.map((e) =>
                      Positioned(
                        left: e.key * 16.0,
                        child: Container(
                          width: 22, height: 22,
                          decoration: BoxDecoration(
                            color: AppColors.bgTertiary, shape: BoxShape.circle,
                            border: Border.all(color: AppColors.bgSecondary, width: 1.5)),
                          child: Center(
                            child: Text(
                              e.value.isNotEmpty ? e.value[0].toUpperCase() : '?',
                              style: AppTextStyles.bodySmall.copyWith(fontSize: 9))),
                        ),
                      )
                    ).toList(),
                  ),
                ),
                const SizedBox(width: 8),
              ],

              // Priority badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: task.priority.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(4)),
                child: Text(task.priority.label,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: task.priority.color, fontSize: 10)),
              ),

              // Overdue indicator
              if (task.isOverdue) ...[
                const SizedBox(width: 6),
                const Icon(Icons.warning_amber_outlined,
                    size: 13, color: AppColors.accentRed),
                const SizedBox(width: 2),
                Text('متأخرة',
                  style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.accentRed, fontSize: 10)),
              ],

              // Due date
              if (task.dueDate != null && !task.isOverdue) ...[
                const SizedBox(width: 6),
                const Icon(Icons.calendar_today_outlined,
                    size: 11, color: AppColors.terminalGray),
                const SizedBox(width: 2),
                Text(task.dueDate!.shortDate,
                  style: AppTextStyles.bodySmall.copyWith(fontSize: 10)),
              ],

              const Spacer(),

              // Comments
              if (task.commentsCount > 0) ...[
                const Icon(Icons.comment_outlined,
                    size: 13, color: AppColors.terminalDimGray),
                const SizedBox(width: 3),
                Text('${task.commentsCount}',
                  style: AppTextStyles.bodySmall.copyWith(fontSize: 10)),
                const SizedBox(width: 6),
              ],

              // Delete (leader only)
              if (isLeader)
                GestureDetector(
                  onTap: () => _confirmDelete(context),
                  child: const Icon(Icons.delete_outline,
                      size: 16, color: AppColors.terminalDimGray),
                ),
            ]),
          ]),
        ),
      ),
    );
  }

  void _showStatusSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.bgOverlay,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        side: BorderSide(color: AppColors.borderDefault)),
      builder: (_) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Row(children: [
              Text('تغيير الحالة', style: AppTextStyles.h3),
              const Spacer(),
              Text(task.title,
                style: AppTextStyles.bodySmall,
                overflow: TextOverflow.ellipsis),
            ]),
          ),
          const Divider(color: AppColors.borderDefault, height: 1),
          ...TaskStatus.values.map((s) => ListTile(
            leading: Container(
              width: 10, height: 10,
              decoration: BoxDecoration(color: s.color, shape: BoxShape.circle)),
            title: Text(s.label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: s.color, fontWeight: FontWeight.w600)),
            trailing: task.status == s
                ? const Icon(Icons.check_circle, color: AppColors.accentGreen, size: 18)
                : null,
            onTap: () { onStatusChange(s); Navigator.pop(context); },
          )),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgOverlay,
        title: Text('حذف المهمة', style: AppTextStyles.h3),
        content: Text('هل أنت متأكد من حذف "${task.title}"؟',
          style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء')),
          TextButton(
            onPressed: () { onDelete(); Navigator.pop(context); },
            style: TextButton.styleFrom(foregroundColor: AppColors.accentRed),
            child: const Text('حذف')),
        ],
      ),
    );
  }
}

// ── Status Chip ───────────────────────────────────────
class _StatusChip extends StatelessWidget {
  final TaskStatus status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: status.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: status.color.withOpacity(0.35))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(status.icon, size: 11, color: status.color),
        const SizedBox(width: 4),
        Text(status.label,
          style: AppTextStyles.bodySmall.copyWith(
              color: status.color, fontSize: 10, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
