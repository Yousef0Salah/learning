// ═══════════════════════════════════════════════════════
//  Data Models — JSON ↔ Domain, matches real API responses
// ═══════════════════════════════════════════════════════

import '../../domain/entities/entities.dart';

// ─────────────────────────────────────────────────────
//  User Model
// ─────────────────────────────────────────────────────
class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    super.avatarUrl,
    required super.role,
    required super.xpEarned,
    required super.dayStreak,
    required super.progressPercent,
    required super.isOnline,
    super.teamId,
    required super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id:              (j['id'] ?? j['_id']).toString(),
    name:            j['name'] ?? '',
    email:           j['email'] ?? '',
    avatarUrl:       j['avatar_url'],
    role:            j['role'] ?? 'learner',
    xpEarned:        j['xp_earned'] ?? 0,
    dayStreak:       j['day_streak'] ?? j['streak'] ?? 0,
    progressPercent: (j['progress_percent'] ?? j['progress'] ?? 0).toDouble(),
    isOnline:        j['is_online'] ?? false,
    teamId:          j['team_id']?.toString(),
    createdAt:       _parseDate(j['created_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'email': email,
    'avatar_url': avatarUrl, 'role': role,
    'xp_earned': xpEarned, 'day_streak': dayStreak,
    'progress_percent': progressPercent,
    'is_online': isOnline, 'team_id': teamId,
    'created_at': createdAt.toIso8601String(),
  };
}

// ─────────────────────────────────────────────────────
//  Team Models
// ─────────────────────────────────────────────────────
class TeamModel extends TeamEntity {
  const TeamModel({
    required super.id,
    required super.name,
    super.description,
    super.joinCode,
    required super.leaderId,
    required super.members,
    required super.sections,
    required super.createdAt,
  });

  factory TeamModel.fromJson(Map<String, dynamic> j) => TeamModel(
    id:          (j['id'] ?? j['_id']).toString(),
    name:        j['name'] ?? '',
    description: j['description'],
    joinCode:    j['join_code'] ?? j['code'],
    leaderId:    (j['leader_id'] ?? j['leader']?['id'] ?? '').toString(),
    members:     (j['members'] as List? ?? [])
                   .map((m) => TeamMemberModel.fromJson(m)).toList(),
    sections:    (j['sections'] as List? ?? [])
                   .map((s) => TeamSectionModel.fromJson(s)).toList(),
    createdAt:   _parseDate(j['created_at']),
  );
}

class TeamMemberModel extends TeamMemberEntity {
  const TeamMemberModel({
    required super.userId,
    required super.name,
    super.avatarUrl,
    required super.role,
    required super.isOnline,
    required super.joinedAt,
  });

  factory TeamMemberModel.fromJson(Map<String, dynamic> j) {
    final user = j['user'] ?? j;
    return TeamMemberModel(
      userId:    (user['id'] ?? user['user_id'] ?? j['user_id']).toString(),
      name:      user['name'] ?? '',
      avatarUrl: user['avatar_url'],
      role:      j['role'] ?? 'member',
      isOnline:  user['is_online'] ?? false,
      joinedAt:  _parseDate(j['joined_at'] ?? j['created_at']),
    );
  }
}

class TeamSectionModel extends TeamSectionEntity {
  const TeamSectionModel({
    required super.id,
    required super.teamId,
    required super.name,
    required super.isGeneral,
    required super.memberIds,
  });

  factory TeamSectionModel.fromJson(Map<String, dynamic> j) => TeamSectionModel(
    id:        (j['id']).toString(),
    teamId:    (j['team_id']).toString(),
    name:      j['name'] ?? '',
    isGeneral: j['is_general'] ?? j['name'] == 'General',
    memberIds: (j['members'] as List? ?? [])
                 .map((m) => (m['id'] ?? m['user_id']).toString()).toList(),
  );
}

// ─────────────────────────────────────────────────────
//  Message Model — matches team_messages table
// ─────────────────────────────────────────────────────
class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    required super.teamId,
    required super.senderId,
    required super.senderName,
    super.senderAvatar,
    required super.content,
    required super.type,
    required super.sentAt,
    super.canDelete,
  });

  factory MessageModel.fromJson(Map<String, dynamic> j) {
    final sender = j['user'] ?? j['sender'] ?? {};
    return MessageModel(
      id:           (j['id']).toString(),
      teamId:       (j['team_id']).toString(),
      senderId:     (sender['id'] ?? j['user_id']).toString(),
      senderName:   sender['name'] ?? '',
      senderAvatar: sender['avatar_url'],
      content:      j['content'] ?? '',
      type:         _parseMessageType(j['type']),
      sentAt:       _parseDate(j['created_at'] ?? j['sent_at']),
      canDelete:    j['can_delete'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'content': content,
    'type': type.name,
  };

  static MessageType _parseMessageType(String? t) {
    switch (t) {
      case 'image':  return MessageType.image;
      case 'file':   return MessageType.file;
      case 'system': return MessageType.system;
      default:       return MessageType.text;
    }
  }
}

// ─────────────────────────────────────────────────────
//  Task Model — TODO|IN_PROGRESS|REVIEW|DONE
// ─────────────────────────────────────────────────────
class TaskModel extends TaskEntity {
  const TaskModel({
    required super.id,
    required super.teamId,
    required super.title,
    super.description,
    required super.assigneeIds,
    required super.assigneeNames,
    required super.createdById,
    required super.status,
    required super.priority,
    super.label,
    super.dueDate,
    super.commentsCount,
    required super.createdAt,
    super.completedAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> j) {
    // Multi-assignees via team_task_assignees pivot
    final assignees = j['assignees'] as List? ?? j['members'] as List? ?? [];
    return TaskModel(
      id:            (j['id']).toString(),
      teamId:        (j['team_id']).toString(),
      title:         j['title'] ?? '',
      description:   j['description'],
      assigneeIds:   assignees.map((a) => (a['id'] ?? a['user_id']).toString()).toList(),
      assigneeNames: assignees.map((a) => (a['name'] ?? '').toString()).toList(),
      createdById:   (j['created_by'] ?? j['creator_id'] ?? '').toString(),
      status:        _parseStatus(j['status']),
      priority:      _parsePriority(j['priority']),
      label:         j['label'],
      dueDate:       j['due_date'] != null ? DateTime.tryParse(j['due_date']) : null,
      commentsCount: j['comments_count'] ?? 0,
      createdAt:     _parseDate(j['created_at']),
      completedAt:   j['completed_at'] != null ? DateTime.tryParse(j['completed_at']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    if (description != null) 'description': description,
    'assignee_ids': assigneeIds,
    'status': _statusToString(status),
    'priority': priority.name,
    if (label != null) 'label': label,
    if (dueDate != null) 'due_date': dueDate!.toIso8601String(),
  };

  static TaskStatus _parseStatus(String? s) {
    switch (s) {
      case 'IN_PROGRESS': return TaskStatus.inProgress;
      case 'REVIEW':      return TaskStatus.review;
      case 'DONE':        return TaskStatus.done;
      default:            return TaskStatus.todo;
    }
  }

  static String _statusToString(TaskStatus s) {
    switch (s) {
      case TaskStatus.todo:       return 'TODO';
      case TaskStatus.inProgress: return 'IN_PROGRESS';
      case TaskStatus.review:     return 'REVIEW';
      case TaskStatus.done:       return 'DONE';
    }
  }

  static TaskPriority _parsePriority(String? p) {
    switch (p) {
      case 'medium': return TaskPriority.medium;
      case 'high':   return TaskPriority.high;
      case 'urgent': return TaskPriority.urgent;
      default:       return TaskPriority.low;
    }
  }
}

// ─────────────────────────────────────────────────────
//  Notification Model — task_assigned | task_status_changed
//                       task_comment  | member_joined | system
// ─────────────────────────────────────────────────────
class NotificationModel extends NotificationEntity {
  const NotificationModel({
    required super.id,
    required super.userId,
    required super.type,
    required super.title,
    required super.body,
    required super.isRead,
    super.data,
    required super.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> j) =>
      NotificationModel(
        id:        (j['id']).toString(),
        userId:    (j['user_id']).toString(),
        type:      j['type'] ?? 'system',
        title:     j['title'] ?? '',
        body:      j['body'] ?? j['message'] ?? '',
        isRead:    j['is_read'] ?? false,
        data:      j['data'] != null
                     ? Map<String, dynamic>.from(j['data'])
                     : null,
        createdAt: _parseDate(j['created_at']),
      );
}

// ─────────────────────────────────────────────────────
//  Progress Model — from /api/analytics
// ─────────────────────────────────────────────────────
class ProgressModel extends ProgressEntity {
  const ProgressModel({
    required super.userId,
    required super.totalTracks,
    required super.completedTracks,
    required super.totalCourses,
    required super.completedCourses,
    required super.totalTopics,
    required super.viewedTopics,
    required super.totalQuizzes,
    required super.passedQuizzes,
    required super.xpEarned,
    required super.dayStreak,
    required super.overallPercent,
    required super.activityHistory,
    required super.skills,
  });

  factory ProgressModel.fromJson(Map<String, dynamic> j) {
    // /api/analytics returns a combined object
    final heatmap = j['heatmap'] as List? ?? j['activity_history'] as List? ?? [];
    final skillsRaw = j['skills'] as List? ?? [];
    return ProgressModel(
      userId:           (j['user_id'] ?? '').toString(),
      totalTracks:      j['total_tracks'] ?? 0,
      completedTracks:  j['completed_tracks'] ?? 0,
      totalCourses:     j['total_courses'] ?? 0,
      completedCourses: j['completed_courses'] ?? 0,
      totalTopics:      j['total_topics'] ?? 0,
      viewedTopics:     j['viewed_topics'] ?? 0,
      totalQuizzes:     j['total_quizzes'] ?? 0,
      passedQuizzes:    j['passed_quizzes'] ?? 0,
      xpEarned:         j['xp_earned'] ?? j['xp'] ?? 0,
      dayStreak:        j['day_streak'] ?? j['streak'] ?? 0,
      overallPercent:   (j['overall_percent'] ?? j['progress'] ?? 0).toDouble(),
      activityHistory:  heatmap.map((e) => DailyActivityEntity(
        date:          _parseDate(e['date']),
        activityLevel: e['level'] ?? e['count'] ?? 0,
        xpEarned:      e['xp'] ?? 0,
      )).toList(),
      skills: skillsRaw.map((s) => SkillEntity(
        name:  s['name'] ?? '',
        score: (s['score'] ?? s['value'] ?? 0).toDouble(),
      )).toList(),
    );
  }
}

// ─────────────────────────────────────────────────────
//  Auth Response Model
// ─────────────────────────────────────────────────────
class AuthResponseModel {
  final String accessToken;
  final String? refreshToken;
  final UserModel user;

  AuthResponseModel({
    required this.accessToken,
    this.refreshToken,
    required this.user,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> j) {
    final data = j['data'] ?? j;
    return AuthResponseModel(
      accessToken:  data['token'] ?? data['access_token'] ?? '',
      refreshToken: data['refresh_token'],
      user:         UserModel.fromJson(data['user'] ?? {}),
    );
  }
}

// ─────────────────────────────────────────────────────
//  Helpers
// ─────────────────────────────────────────────────────
DateTime _parseDate(dynamic v) {
  if (v == null) return DateTime.now();
  if (v is DateTime) return v;
  try { return DateTime.parse(v.toString()); } catch (_) { return DateTime.now(); }
}
