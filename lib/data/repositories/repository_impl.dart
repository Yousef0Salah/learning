// ═══════════════════════════════════════════════════════
//  Repository Implementations
// ═══════════════════════════════════════════════════════

import '../../core/services/storage_service.dart';
import '../../data/datasources/remote/remote_data_sources.dart';
import '../../domain/entities/entities.dart';
import '../../domain/repositories/repositories.dart';

// ── Auth Repository Implementation ────────────────────
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final StorageService _storage;

  AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required StorageService storage,
  })  : _remote = remote,
        _storage = storage;

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    final data = await _remote.login(email: email, password: password);
    // Save tokens
    await _storage.saveToken(data.accessToken);
    if (data.refreshToken != null) {
      await _storage.saveRefreshToken(data.refreshToken!);
    }
    // Save & return user
    final user = data.user;
    await _storage.saveUser(user);
    return user;
  }

  @override
  Future<UserEntity> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final data =
        await _remote.register(name: name, email: email, password: password);
    await _storage.saveToken(data.accessToken);
    if (data.refreshToken != null) {
      await _storage.saveRefreshToken(data.refreshToken!);
    }
    final user = data.user;
    await _storage.saveUser(user);
    return user;
  }

  @override
  Future<void> logout() async {
    try {
      await _remote.logout();
    } catch (_) {
      // Clear locally even if server call fails
    }
    await _storage.clearAll();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final token = await _storage.getToken();
    if (token == null) return null;
    // Return cached user
    return _storage.getUser();
  }

  @override
  Future<void> updateProfile({String? name, String? avatarUrl}) async {
    final user = await _remote.updateProfile(name: name, avatarUrl: avatarUrl);
    await _storage.saveUser(user);
  }
}

// ── Chat Repository Implementation ────────────────────
class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource _remote;
  ChatRepositoryImpl(this._remote);

  @override
  Future<List<MessageEntity>> getMessages({
    required String teamId,
    int page = 1,
    int limit = 20,
  }) async {
    return await _remote.getMessages(teamId: teamId);
  }

  @override
  Future<MessageEntity> sendMessage({
    required String teamId,
    required String content,
    MessageType type = MessageType.text,
  }) async {
    return await _remote.sendMessage(
        teamId: teamId, content: content, type: type.name);
  }

  @override
  Future<void> markAsRead(String messageId) async {
    await _remote.markAsRead(messageId);
  }

  @override
  Future<void> markAllAsRead(String teamId) async {
    await _remote.markAllAsRead(teamId);
  }
}

// ── Task Repository Implementation ────────────────────
class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource _remote;
  TaskRepositoryImpl(this._remote);

  @override
  Future<List<TaskEntity>> getTeamTasks(String teamId) async {
    return await _remote.getTeamTasks(teamId);
  }

  @override
  Future<TaskEntity> getTask(String taskId) async {
    return await _remote.getTask(taskId);
  }

  @override
  Future<TaskEntity> createTask({
    required String teamId,
    required String title,
    String? description,
    required String assignedToId,
    required TaskPriority priority,
    DateTime? dueDate,
  }) async {
    return await _remote.createTask(
      teamId: teamId,
      title: title,
      description: description,
      assigneeIds: [assignedToId],
      priority: priority.name,
      dueDate: dueDate?.toIso8601String(),
    );
  }

  @override
  Future<TaskEntity> updateTaskStatus({
    required String taskId,
    required TaskStatus status,
  }) async {
    return await _remote.updateTaskStatus(taskId: taskId, status: status.name);
  }

  @override
  Future<TaskEntity> updateTask({
    required String taskId,
    String? title,
    String? description,
    TaskPriority? priority,
    DateTime? dueDate,
  }) async {
    // TODO: add updateTask to remote source
    throw UnimplementedError();
  }

  @override
  Future<void> deleteTask(String taskId) async {
    await _remote.deleteTask(taskId);
  }
}

// ── Notification Repository Implementation ────────────
class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDataSource _remote;
  NotificationRepositoryImpl(this._remote);

  @override
  Future<List<NotificationEntity>> getAll() async {
    return await _remote.getAll();
  }

  @override
  Future<void> markRead(String notificationId) async {
    await _remote.markRead(notificationId);
  }

  @override
  Future<void> markAllRead() async {
    await _remote.markAllRead();
  }

  @override
  Future<void> delete(String notificationId) async {
    await _remote.delete(notificationId);
  }
}

// ── Progress Repository Implementation ────────────────
class ProgressRepositoryImpl implements ProgressRepository {
  final ProgressRemoteDataSource _remote;
  ProgressRepositoryImpl(this._remote);

  @override
  Future<ProgressEntity> getUserProgress(String userId) async {
    return await _remote.getUserProgress(userId);
  }

  @override
  Future<List<DailyActivityEntity>> getActivityHistory({
    required String userId,
    int days = 90,
  }) async {
    final progress = await _remote.getUserProgress(userId);
    return progress.activityHistory;
  }
}
