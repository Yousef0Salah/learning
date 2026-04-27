// ═══════════════════════════════════════════════════════
//  Domain Repository Interfaces
// ═══════════════════════════════════════════════════════

import '../../domain/entities/entities.dart';

// ── Auth Repository ───────────────────────────────────
abstract class AuthRepository {
  Future<UserEntity> login({
    required String email,
    required String password,
  });

  Future<UserEntity> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<UserEntity?> getCurrentUser();

  Future<void> updateProfile({
    String? name,
    String? avatarUrl,
  });
}

// ── Team Repository ───────────────────────────────────
abstract class TeamRepository {
  Future<TeamEntity> getMyTeam();

  Future<List<UserEntity>> getTeamMembers(String teamId);

  Future<void> inviteMember(String teamId, String email);

  Future<void> removeMember(String teamId, String userId);
}

// ── Chat Repository ───────────────────────────────────
abstract class ChatRepository {
  Future<List<MessageEntity>> getMessages({
    required String teamId,
    int page = 1,
    int limit = 20,
  });

  Future<MessageEntity> sendMessage({
    required String teamId,
    required String content,
    MessageType type = MessageType.text,
  });

  Future<void> markAsRead(String messageId);

  Future<void> markAllAsRead(String teamId);
}

// ── Task Repository ───────────────────────────────────
abstract class TaskRepository {
  Future<List<TaskEntity>> getTeamTasks(String teamId);

  Future<TaskEntity> getTask(String taskId);

  Future<TaskEntity> createTask({
    required String teamId,
    required String title,
    String? description,
    required String assignedToId,
    required TaskPriority priority,
    DateTime? dueDate,
  });

  Future<TaskEntity> updateTaskStatus({
    required String taskId,
    required TaskStatus status,
  });

  Future<TaskEntity> updateTask({
    required String taskId,
    String? title,
    String? description,
    TaskPriority? priority,
    DateTime? dueDate,
  });

  Future<void> deleteTask(String taskId);
}

// ── Notification Repository ───────────────────────────
abstract class NotificationRepository {
  Future<List<NotificationEntity>> getAll();

  Future<void> markRead(String notificationId);

  Future<void> markAllRead();

  Future<void> delete(String notificationId);
}

// ── Progress Repository ───────────────────────────────
abstract class ProgressRepository {
  Future<ProgressEntity> getUserProgress(String userId);

  Future<List<DailyActivityEntity>> getActivityHistory({
    required String userId,
    int days = 90,
  });
}
