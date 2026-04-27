// ═══════════════════════════════════════════════════════
//  Remote Data Sources — Real API endpoints from backend
// ═══════════════════════════════════════════════════════

import '../../../core/network/api_client.dart';
import '../../../core/constants/app_constants.dart';
import '../../models/models.dart';

// ─────────────────────────────────────────────────────
//  Auth Remote Source
//  POST /api/auth/register  → { success, data: { token, user } }
//  POST /api/auth/login     → { success, data: { token, user } }
//  POST /api/auth/logout
//  GET  /api/auth/me
//  POST /api/auth/refresh
// ─────────────────────────────────────────────────────
class AuthRemoteDataSource {
  final ApiClient _client;
  AuthRemoteDataSource(this._client);

  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    final res = await _client.post(
      ApiEndpoints.login,
      data: {'email': email, 'password': password},
    );
    return AuthResponseModel.fromJson(res.data);
  }

  Future<AuthResponseModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await _client.post(
      ApiEndpoints.register,
      data: {'name': name, 'email': email, 'password': password},
    );
    return AuthResponseModel.fromJson(res.data);
  }

  Future<UserModel> getMe() async {
    final res = await _client.get(ApiEndpoints.me);
    final data = res.data['data'] ?? res.data;
    return UserModel.fromJson(data['user'] ?? data);
  }

  Future<UserModel> updateProfile({
    String? name,
    String? avatarUrl,
  }) async {
    final res = await _client.patch(
      ApiEndpoints.profileUpdate,
      data: {
        if (name != null) 'name': name,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
      },
    );
    final data = res.data['data'] ?? res.data;
    return UserModel.fromJson(data['user'] ?? data);
  }

  Future<void> logout() async {
    await _client.post(ApiEndpoints.logout);
  }

  Future<String> refreshToken(String refreshToken) async {
    final res = await _client.post(
      ApiEndpoints.refresh,
      data: {'refresh_token': refreshToken},
    );
    return res.data['data']['token'] ?? res.data['token'];
  }
}

// ─────────────────────────────────────────────────────
//  Chat Remote Source
//  GET  /api/teams/{id}/messages?since={timestamp}
//  POST /api/teams/{id}/messages
//  DELETE /api/teams/{id}/messages/{mid}
// ─────────────────────────────────────────────────────
class ChatRemoteDataSource {
  final ApiClient _client;
  ChatRemoteDataSource(this._client);

  /// Polling: fetch messages since last timestamp
  /// Backend returns only new messages after [since]
  Future<List<MessageModel>> getMessages({
    required String teamId,
    DateTime? since,
    int limit = 30,
  }) async {
    final params = <String, dynamic>{'limit': limit};
    if (since != null) {
      params['since'] = since.toIso8601String();
    }

    final res = await _client.get(
      ApiEndpoints.teamMessages(teamId),
      params: params,
    );
    final list = res.data['data'] ?? res.data['messages'] ?? res.data;
    return (list as List).map((m) => MessageModel.fromJson(m)).toList();
  }

  Future<MessageModel> sendMessage({
    required String teamId,
    required String content,
    String type = 'text',
  }) async {
    final res = await _client.post(
      ApiEndpoints.teamMessages(teamId),
      data: {'content': content, 'type': type},
    );
    final data = res.data['data'] ?? res.data['message'] ?? res.data;
    return MessageModel.fromJson(data);
  }

  Future<void> deleteMessage({
    required String teamId,
    required String messageId,
  }) async {
    await _client.delete(
      ApiEndpoints.deleteMessage(teamId, messageId),
    );
  }

  Future<void> markAsRead(String messageId) async {
    await _client.post(
      ApiEndpoints.markAsRead,
      data: {'message_id': messageId},
    );
  }

  Future<void> markAllAsRead(String teamId) async {
    await _client.post(
      ApiEndpoints.markAllAsRead,
      data: {'team_id': teamId},
    );
  }
}

// ─────────────────────────────────────────────────────
//  Task Remote Source
//  GET    /api/teams/{id}/tasks
//  POST   /api/teams/{id}/tasks
//  PUT    /api/teams/{id}/tasks/{tid}
//  DELETE /api/teams/{id}/tasks/{tid}  (leader only)
// ─────────────────────────────────────────────────────
class TaskRemoteDataSource {
  final ApiClient _client;
  TaskRemoteDataSource(this._client);

  Future<List<TaskModel>> getTeamTasks(String teamId) async {
    final res = await _client.get(ApiEndpoints.teamTasks(teamId));
    final list = res.data['data'] ?? res.data['tasks'] ?? res.data;
    return (list as List).map((t) => TaskModel.fromJson(t)).toList();
  }

  Future<TaskModel> getTask(String taskId) async {
    final res = await _client.get('/tasks/$taskId');
    final data = res.data['data'] ?? res.data['task'] ?? res.data;
    return TaskModel.fromJson(data);
  }

  Future<TaskModel> createTask({
    required String teamId,
    required String title,
    String? description,
    required List<String> assigneeIds,
    required String priority,
    String? label,
    String? dueDate,
  }) async {
    final res = await _client.post(
      ApiEndpoints.teamTasks(teamId),
      data: {
        'title': title,
        if (description != null) 'description': description,
        'assignee_ids': assigneeIds,
        'priority': priority,
        'status': 'TODO',
        if (label != null) 'label': label,
        if (dueDate != null) 'due_date': dueDate,
      },
    );
    final data = res.data['data'] ?? res.data['task'] ?? res.data;
    return TaskModel.fromJson(data);
  }

  Future<TaskModel> updateTask({
    required String teamId,
    required String taskId,
    String? title,
    String? description,
    String? status,        // TODO|IN_PROGRESS|REVIEW|DONE
    String? priority,
    List<String>? assigneeIds,
    String? label,
    String? dueDate,
  }) async {
    final res = await _client.put(
      ApiEndpoints.teamTask(teamId, taskId),
      data: {
        if (title != null)       'title': title,
        if (description != null) 'description': description,
        if (status != null)      'status': status,
        if (priority != null)    'priority': priority,
        if (assigneeIds != null) 'assignee_ids': assigneeIds,
        if (label != null)       'label': label,
        if (dueDate != null)     'due_date': dueDate,
      },
    );
    final data = res.data['data'] ?? res.data['task'] ?? res.data;
    return TaskModel.fromJson(data);
  }

  Future<void> deleteTask(String taskId) async {
    await _client.delete('/tasks/$taskId');
  }

  Future<TaskModel> updateTaskStatus({
    required String taskId,
    required String status,
  }) async {
    final res = await _client.put(
      '/tasks/$taskId/status',
      data: {'status': status},
    );
    final data = res.data['data'] ?? res.data['task'] ?? res.data;
    return TaskModel.fromJson(data);
  }
}

// ─────────────────────────────────────────────────────
//  Team Remote Source
//  GET  /api/teams/my-teams
//  POST /api/teams/create
//  POST /api/teams/join
//  GET  /api/teams/{id}
//  GET  /api/teams/{id}/activity
//  GET  /api/teams/{id}/sections
// ─────────────────────────────────────────────────────
class TeamRemoteDataSource {
  final ApiClient _client;
  TeamRemoteDataSource(this._client);

  Future<List<TeamModel>> getMyTeams() async {
    final res = await _client.get(ApiEndpoints.myTeams);
    final list = res.data['data'] ?? res.data['teams'] ?? res.data;
    return (list as List).map((t) => TeamModel.fromJson(t)).toList();
  }

  Future<TeamModel> createTeam({
    required String name,
    String? description,
  }) async {
    final res = await _client.post(
      ApiEndpoints.teamsCreate,
      data: {'name': name, if (description != null) 'description': description},
    );
    final data = res.data['data'] ?? res.data['team'] ?? res.data;
    return TeamModel.fromJson(data);
  }

  Future<TeamModel> joinTeam(String code) async {
    final res = await _client.post(
      ApiEndpoints.teamsJoin,
      data: {'code': code},
    );
    final data = res.data['data'] ?? res.data['team'] ?? res.data;
    return TeamModel.fromJson(data);
  }

  Future<TeamModel> getTeam(String teamId) async {
    final res = await _client.get(ApiEndpoints.team(teamId));
    final data = res.data['data'] ?? res.data['team'] ?? res.data;
    return TeamModel.fromJson(data);
  }

  Future<void> leaveTeam(String teamId) async {
    await _client.post(ApiEndpoints.teamLeave(teamId));
  }

  Future<void> removeMember(String teamId, String userId) async {
    await _client.delete(ApiEndpoints.teamMember(teamId, userId));
  }

  Future<List<Map<String, dynamic>>> getTeamActivity(String teamId) async {
    final res = await _client.get(ApiEndpoints.teamActivity(teamId));
    final list = res.data['data'] ?? res.data['activities'] ?? res.data;
    return (list as List).map((a) => Map<String, dynamic>.from(a)).toList();
  }
}

// ─────────────────────────────────────────────────────
//  Notification Remote Source
//  GET  /api/notifications
//  GET  /api/notifications/unread-count
//  POST /api/notifications/{id}/read
//  POST /api/notifications/read-all
// ─────────────────────────────────────────────────────
class NotificationRemoteDataSource {
  final ApiClient _client;
  NotificationRemoteDataSource(this._client);

  Future<List<NotificationModel>> getAll() async {
    final res = await _client.get(ApiEndpoints.notifications);
    final list = res.data['data'] ?? res.data['notifications'] ?? res.data;
    return (list as List).map((n) => NotificationModel.fromJson(n)).toList();
  }

  Future<int> getUnreadCount() async {
    final res = await _client.get(ApiEndpoints.notificationsUnreadCount);
    final data = res.data['data'] ?? res.data;
    return data['count'] ?? data['unread_count'] ?? 0;
  }

  Future<void> markRead(String id) async {
    await _client.post(ApiEndpoints.notificationRead(id));
  }

  Future<void> markAllRead() async {
    await _client.post(ApiEndpoints.notificationsReadAll);
  }

  Future<void> delete(String notificationId) async {
    await _client.delete('/notifications/$notificationId');
  }
}

// ─────────────────────────────────────────────────────
//  Progress Remote Source
//  GET /api/analytics  → heatmap + weekly + skills + streak
//  GET /api/progress   → overall stats
// ─────────────────────────────────────────────────────
class ProgressRemoteDataSource {
  final ApiClient _client;
  ProgressRemoteDataSource(this._client);

  Future<ProgressModel> getAnalytics() async {
    // Single endpoint returns everything needed
    final res = await _client.get(ApiEndpoints.analytics);
    final data = res.data['data'] ?? res.data;
    return ProgressModel.fromJson(data);
  }

  Future<ProgressModel> getUserProgress(String userId) async {
    final res = await _client.get('/users/$userId/progress');
    final data = res.data['data'] ?? res.data;
    return ProgressModel.fromJson(data);
  }
}
