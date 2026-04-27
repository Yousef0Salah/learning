// ═══════════════════════════════════════════════════════
//  Task BLoC — TODO|IN_PROGRESS|REVIEW|DONE (Kanban)
//  Leader-only: create, delete
//  Members: update status only
// ═══════════════════════════════════════════════════════

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/entities.dart';

// ── Events ────────────────────────────────────────────
abstract class TaskEvent extends Equatable {
  @override List<Object?> get props => [];
}

class TaskLoadRequested extends TaskEvent {
  final String teamId;
  TaskLoadRequested(this.teamId);
  @override List<Object?> get props => [teamId];
}

class TaskStatusChanged extends TaskEvent {
  final String taskId;
  final TaskStatus newStatus;
  TaskStatusChanged({required this.taskId, required this.newStatus});
  @override List<Object?> get props => [taskId, newStatus];
}

class TaskCreated extends TaskEvent {
  final String teamId;
  final String title;
  final String? description;
  final List<String> assigneeIds;   // multi-assignee
  final TaskPriority priority;
  final String? label;
  final DateTime? dueDate;
  TaskCreated({
    required this.teamId,
    required this.title,
    this.description,
    required this.assigneeIds,
    required this.priority,
    this.label,
    this.dueDate,
  });
  @override List<Object?> get props => [title];
}

class TaskDeleted extends TaskEvent {
  final String teamId;
  final String taskId;
  TaskDeleted({required this.teamId, required this.taskId});
  @override List<Object?> get props => [taskId];
}

class TaskFilterChanged extends TaskEvent {
  final TaskStatus? filterStatus;
  TaskFilterChanged(this.filterStatus);
}

class TaskRefreshed extends TaskEvent {
  final String teamId;
  TaskRefreshed(this.teamId);
}

// ── States ────────────────────────────────────────────
abstract class TaskState extends Equatable {
  @override List<Object?> get props => [];
}

class TaskInitial extends TaskState {}
class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<TaskEntity> allTasks;
  final TaskStatus? activeFilter;
  final bool isOperating;    // while create/delete in progress

  TaskLoaded({
    required this.allTasks,
    this.activeFilter,
    this.isOperating = false,
  });

  List<TaskEntity> get filteredTasks => activeFilter == null
      ? allTasks
      : allTasks.where((t) => t.status == activeFilter).toList();

  // Kanban columns
  List<TaskEntity> get todoTasks       => allTasks.where((t) => t.status == TaskStatus.todo).toList();
  List<TaskEntity> get inProgressTasks => allTasks.where((t) => t.status == TaskStatus.inProgress).toList();
  List<TaskEntity> get reviewTasks     => allTasks.where((t) => t.status == TaskStatus.review).toList();
  List<TaskEntity> get doneTasks       => allTasks.where((t) => t.status == TaskStatus.done).toList();
  List<TaskEntity> get overdueTasks    => allTasks.where((t) => t.isOverdue).toList();

  TaskLoaded copyWith({
    List<TaskEntity>? allTasks,
    TaskStatus? activeFilter,
    bool clearFilter = false,
    bool? isOperating,
  }) => TaskLoaded(
    allTasks:     allTasks     ?? this.allTasks,
    activeFilter: clearFilter  ? null : (activeFilter ?? this.activeFilter),
    isOperating:  isOperating  ?? this.isOperating,
  );

  @override List<Object?> get props => [allTasks, activeFilter, isOperating];
}

class TaskError extends TaskState {
  final String message;
  TaskError(this.message);
  @override List<Object?> get props => [message];
}

class TaskOperationSuccess extends TaskState {
  final String message;
  final List<TaskEntity> tasks;
  TaskOperationSuccess({required this.message, required this.tasks});
  @override List<Object?> get props => [message];
}

// ── BLoC ──────────────────────────────────────────────
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  TaskBloc() : super(TaskInitial()) {
    on<TaskLoadRequested>(_onLoad);
    on<TaskRefreshed>(_onRefresh);
    on<TaskStatusChanged>(_onStatusChanged);
    on<TaskCreated>(_onCreated);
    on<TaskDeleted>(_onDeleted);
    on<TaskFilterChanged>(_onFilterChanged);
  }

  Future<void> _onLoad(TaskLoadRequested e, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      // TODO: final tasks = await taskRepository.getTeamTasks(e.teamId);
      emit(TaskLoaded(allTasks: []));
    } catch (_) {
      emit(TaskError('فشل تحميل المهام'));
    }
  }

  Future<void> _onRefresh(TaskRefreshed e, Emitter<TaskState> emit) async {
    if (state is TaskLoaded) {
      final cur = state as TaskLoaded;
      try {
        // TODO: final tasks = await taskRepository.getTeamTasks(e.teamId);
        emit(cur.copyWith(allTasks: cur.allTasks));
      } catch (_) {}
    }
  }

  Future<void> _onStatusChanged(TaskStatusChanged e, Emitter<TaskState> emit) async {
    if (state is! TaskLoaded) return;
    final cur = state as TaskLoaded;
    // Optimistic update
    final updated = cur.allTasks.map((t) {
      if (t.id != e.taskId) return t;
      // Return same task with updated status (real impl uses copyWith)
      return t;
    }).toList();
    emit(cur.copyWith(allTasks: updated));
    try {
      // TODO: await taskRepository.updateTaskStatus(taskId: e.taskId, status: e.newStatus)
    } catch (_) {
      // Rollback on error
      emit(cur);
      emit(TaskError('فشل تحديث حالة المهمة'));
    }
  }

  Future<void> _onCreated(TaskCreated e, Emitter<TaskState> emit) async {
    if (state is! TaskLoaded) return;
    final cur = state as TaskLoaded;
    emit(cur.copyWith(isOperating: true));
    try {
      // TODO: final task = await taskRepository.createTask(...)
      // emit(cur.copyWith(allTasks: [...cur.allTasks, task], isOperating: false));
      emit(cur.copyWith(isOperating: false));
      add(TaskRefreshed(e.teamId)); // Refresh to get server state
    } catch (_) {
      emit(cur.copyWith(isOperating: false));
      emit(TaskError('فشل إنشاء المهمة'));
    }
  }

  Future<void> _onDeleted(TaskDeleted e, Emitter<TaskState> emit) async {
    if (state is! TaskLoaded) return;
    final cur = state as TaskLoaded;
    emit(cur.copyWith(isOperating: true));
    try {
      // TODO: await taskRepository.deleteTask(teamId: e.teamId, taskId: e.taskId)
      final updated = cur.allTasks.where((t) => t.id != e.taskId).toList();
      emit(cur.copyWith(allTasks: updated, isOperating: false));
    } catch (_) {
      emit(cur.copyWith(isOperating: false));
      emit(TaskError('فشل حذف المهمة'));
    }
  }

  void _onFilterChanged(TaskFilterChanged e, Emitter<TaskState> emit) {
    if (state is TaskLoaded) {
      final cur = state as TaskLoaded;
      if (e.filterStatus == null) {
        emit(cur.copyWith(clearFilter: true));
      } else {
        emit(cur.copyWith(activeFilter: e.filterStatus));
      }
    }
  }
}
