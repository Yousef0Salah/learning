// ═══════════════════════════════════════════════════════
//  Domain Entities — Updated to match real backend schema
// ═══════════════════════════════════════════════════════

import 'package:equatable/equatable.dart';

// ─────────────────────────────────────────────────────
//  User Entity
// ─────────────────────────────────────────────────────
class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? avatarUrl;
  final String role;           // 'learner' | 'admin'
  final int xpEarned;
  final int dayStreak;
  final double progressPercent;
  final bool isOnline;
  final String? teamId;
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    required this.role,
    required this.xpEarned,
    required this.dayStreak,
    required this.progressPercent,
    required this.isOnline,
    this.teamId,
    required this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  @override
  List<Object?> get props => [id, email, role];
}

// ─────────────────────────────────────────────────────
//  Team Entity
// ─────────────────────────────────────────────────────
class TeamEntity extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String? joinCode;
  final String leaderId;
  final List<TeamMemberEntity> members;
  final List<TeamSectionEntity> sections;
  final DateTime createdAt;

  const TeamEntity({
    required this.id,
    required this.name,
    this.description,
    this.joinCode,
    required this.leaderId,
    required this.members,
    required this.sections,
    required this.createdAt,
  });

  bool isLeader(String userId) => leaderId == userId;

  @override
  List<Object?> get props => [id];
}

// ─────────────────────────────────────────────────────
//  Team Member Entity
// ─────────────────────────────────────────────────────
class TeamMemberEntity extends Equatable {
  final String userId;
  final String name;
  final String? avatarUrl;
  final String role;        // 'leader' | 'member'
  final bool isOnline;
  final DateTime joinedAt;

  const TeamMemberEntity({
    required this.userId,
    required this.name,
    this.avatarUrl,
    required this.role,
    required this.isOnline,
    required this.joinedAt,
  });

  bool get isLeader => role == 'leader';

  @override
  List<Object?> get props => [userId];
}

// ─────────────────────────────────────────────────────
//  Team Section Entity
// ─────────────────────────────────────────────────────
class TeamSectionEntity extends Equatable {
  final String id;
  final String teamId;
  final String name;           // 'General', 'Frontend', 'Backend' …
  final bool isGeneral;        // General section can't be deleted
  final List<String> memberIds;

  const TeamSectionEntity({
    required this.id,
    required this.teamId,
    required this.name,
    required this.isGeneral,
    required this.memberIds,
  });

  @override
  List<Object?> get props => [id];
}

// ─────────────────────────────────────────────────────
//  Message Entity — matches team_messages table
// ─────────────────────────────────────────────────────
class MessageEntity extends Equatable {
  final String id;
  final String teamId;
  final String senderId;
  final String senderName;
  final String? senderAvatar;
  final String content;
  final MessageType type;
  final DateTime sentAt;
  final bool canDelete;   // sender can delete their own

  const MessageEntity({
    required this.id,
    required this.teamId,
    required this.senderId,
    required this.senderName,
    this.senderAvatar,
    required this.content,
    required this.type,
    required this.sentAt,
    this.canDelete = false,
  });

  @override
  List<Object?> get props => [id];
}

enum MessageType { text, image, file, system }

// ─────────────────────────────────────────────────────
//  Task Entity — matches team_tasks + task status enum
//  Status: TODO → IN_PROGRESS → REVIEW → DONE
// ─────────────────────────────────────────────────────
class TaskEntity extends Equatable {
  final String id;
  final String teamId;
  final String title;
  final String? description;
  final List<String> assigneeIds;      // multi-assignee via team_task_assignees
  final List<String> assigneeNames;
  final String createdById;
  final TaskStatus status;             // TODO|IN_PROGRESS|REVIEW|DONE
  final TaskPriority priority;
  final String? label;
  final DateTime? dueDate;
  final int commentsCount;
  final DateTime createdAt;
  final DateTime? completedAt;

  const TaskEntity({
    required this.id,
    required this.teamId,
    required this.title,
    this.description,
    required this.assigneeIds,
    required this.assigneeNames,
    required this.createdById,
    required this.status,
    required this.priority,
    this.label,
    this.dueDate,
    this.commentsCount = 0,
    required this.createdAt,
    this.completedAt,
  });

  bool get isOverdue =>
      dueDate != null &&
      DateTime.now().isAfter(dueDate!) &&
      status != TaskStatus.done;

  @override
  List<Object?> get props => [id];
}

// Matches backend: TODO | IN_PROGRESS | REVIEW | DONE
enum TaskStatus { todo, inProgress, review, done }

enum TaskPriority { low, medium, high, urgent }

// ─────────────────────────────────────────────────────
//  Notification Entity — matches notifications table
//  Types: task_assigned | task_status_changed |
//         task_comment  | member_joined | system
// ─────────────────────────────────────────────────────
class NotificationEntity extends Equatable {
  final String id;
  final String userId;
  final String type;              // raw string from backend
  final String title;
  final String body;
  final bool isRead;
  final Map<String, dynamic>? data;
  final DateTime createdAt;

  const NotificationEntity({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    required this.isRead,
    this.data,
    required this.createdAt,
  });

  NotificationType get notifType {
    switch (type) {
      case 'task_assigned':
      case 'task_status_changed':
      case 'task_comment':
        return NotificationType.task;
      case 'member_joined':
        return NotificationType.team;
      default:
        return NotificationType.system;
    }
  }

  @override
  List<Object?> get props => [id];
}

enum NotificationType { task, team, system, message, progress }

// ─────────────────────────────────────────────────────
//  Progress Entity — from /api/analytics endpoint
// ─────────────────────────────────────────────────────
class ProgressEntity extends Equatable {
  final String userId;
  final int totalTracks;
  final int completedTracks;
  final int totalCourses;
  final int completedCourses;
  final int totalTopics;
  final int viewedTopics;
  final int totalQuizzes;
  final int passedQuizzes;
  final int xpEarned;
  final int dayStreak;
  final double overallPercent;
  final List<DailyActivityEntity> activityHistory;  // heatmap
  final List<SkillEntity> skills;                   // radar chart

  const ProgressEntity({
    required this.userId,
    required this.totalTracks,
    required this.completedTracks,
    required this.totalCourses,
    required this.completedCourses,
    required this.totalTopics,
    required this.viewedTopics,
    required this.totalQuizzes,
    required this.passedQuizzes,
    required this.xpEarned,
    required this.dayStreak,
    required this.overallPercent,
    required this.activityHistory,
    required this.skills,
  });

  @override
  List<Object?> get props => [userId];
}

class DailyActivityEntity extends Equatable {
  final DateTime date;
  final int activityLevel; // 0-4 like GitHub heatmap
  final int xpEarned;

  const DailyActivityEntity({
    required this.date,
    required this.activityLevel,
    required this.xpEarned,
  });

  @override
  List<Object?> get props => [date];
}

class SkillEntity extends Equatable {
  final String name;
  final double score; // 0.0 - 1.0

  const SkillEntity({required this.name, required this.score});

  @override
  List<Object?> get props => [name];
}
