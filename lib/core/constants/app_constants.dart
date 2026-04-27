// ═══════════════════════════════════════════════════════
//  App Constants — Updated from real backend API docs
// ═══════════════════════════════════════════════════════

class AppConstants {
  AppConstants._();

  // ── App Info ──────────────────────────────────────────
  static const String appName    = 'LearningGuided';
  static const String appVersion = '1.0.0';

  // ── API (Laravel backend on port 8000) ─────────────────
  static const String baseUrl        = 'http://10.0.2.2:8000/api';
  static const String wsUrl          = 'ws://localhost:8000';
  static const int    connectTimeout = 30000;
  static const int    receiveTimeout = 30000;

  // ── Secure Storage Keys ───────────────────────────────
  static const String tokenKey        = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userKey         = 'user_data';
  static const String themeKey        = 'app_theme';
  static const String langKey         = 'app_language';

  // ── Hive Boxes ────────────────────────────────────────
  static const String messagesBox      = 'messages_box';
  static const String tasksBox         = 'tasks_box';
  static const String notificationsBox = 'notifications_box';

  // ── Pagination ────────────────────────────────────────
  static const int pageSize = 20;

  // ── Chat polling interval (3 sec — matches web) ───────
  static const int chatPollingSeconds         = 3;
  static const int notificationPollingSeconds = 30;

  // ── Animation Durations ───────────────────────────────
  static const Duration shortAnimation  = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation   = Duration(milliseconds: 600);

  // ── Task Status — matches backend enum ────────────────
  static const String taskTodo       = 'TODO';
  static const String taskInProgress = 'IN_PROGRESS';
  static const String taskReview     = 'REVIEW';
  static const String taskDone       = 'DONE';

  // ── Task Priority ─────────────────────────────────────
  static const String priorityLow    = 'low';
  static const String priorityMedium = 'medium';
  static const String priorityHigh   = 'high';
  static const String priorityUrgent = 'urgent';

  // ── User Track Status ─────────────────────────────────
  static const String trackActive    = 'active';
  static const String trackWaitlist  = 'waitlist';
  static const String trackCompleted = 'completed';

  // ── User Role ─────────────────────────────────────────
  static const String roleAdmin  = 'admin';
  static const String roleLearner = 'learner';

  // ── Team Role ─────────────────────────────────────────
  static const String teamRoleLeader = 'leader';
  static const String teamRoleMember = 'member';

  // ── Notification Types — matches backend ──────────────
  static const String notifTaskAssigned      = 'task_assigned';
  static const String notifTaskStatusChanged = 'task_status_changed';
  static const String notifTaskComment       = 'task_comment';
  static const String notifMemberJoined      = 'member_joined';
  static const String notifSystem            = 'system';
}

// ═══════════════════════════════════════════════════════
//  API Endpoints — exact match to Laravel routes
// ═══════════════════════════════════════════════════════
class ApiEndpoints {
  ApiEndpoints._();

  // ── Auth ──────────────────────────────────────────────
  static const String register  = '/auth/register';
  static const String login     = '/auth/login';
  static const String logout    = '/auth/logout';
  static const String me        = '/auth/me';
  static const String refresh   = '/auth/refresh';

  // ── Profile ───────────────────────────────────────────
  static const String profile       = '/profile';
  static const String profileUpdate = '/profile/update';

  // ── Progress & Analytics ──────────────────────────────
  static const String progress  = '/progress';
  static const String analytics = '/analytics';

  // ── Notifications ─────────────────────────────────────
  static const String notifications           = '/notifications';
  static const String notificationsUnreadCount = '/notifications/unread-count';
  static String notificationRead(String id)   => '/notifications/$id/read';
  static const String notificationsReadAll    = '/notifications/read-all';

  // ── Teams ─────────────────────────────────────────────
  static const String myTeams     = '/teams/my-teams';
  static const String teamsCreate = '/teams/create';
  static const String teamsJoin   = '/teams/join';
  static String team(String id)         => '/teams/$id';
  static String teamLeave(String id)    => '/teams/$id/leave';
  static String teamProgress(String id) => '/teams/$id/progress';
  static String teamActivity(String id) => '/teams/$id/activity';
  static String teamMember(String tid, String uid) => '/teams/$tid/members/$uid';

  // ── Team Sections ─────────────────────────────────────
  static String teamSections(String id) => '/teams/$id/sections';

  // ── Team Tasks ────────────────────────────────────────
  static String teamTasks(String id)              => '/teams/$id/tasks';
  static String teamTask(String tid, String taskId) => '/teams/$tid/tasks/$taskId';

  // ── Team Chat ─────────────────────────────────────────
  static String teamMessages(String id) => '/teams/$id/messages';
  static String deleteMessage(String tid, String mid) => '/teams/$tid/messages/$mid';
  static const String markAsRead = '/messages/mark-as-read';
  static const String markAllAsRead = '/messages/mark-all-as-read';

  // ── Team Notes ────────────────────────────────────────
  static String teamNotes(String id) => '/teams/$id/notes';
}

// ═══════════════════════════════════════════════════════
//  App Routes — GoRouter paths
// ═══════════════════════════════════════════════════════
class AppRoutes {
  AppRoutes._();

  // ── Auth ──────────────────────────────────────────────
  static const String splash   = '/';
  static const String login    = '/login';
  static const String register = '/register';

  // ── Shell tabs ────────────────────────────────────────
  static const String dashboard     = '/home/dashboard';
  static const String progress      = '/home/progress';
  static const String team          = '/home/team';
  static const String notifications = '/home/notifications';
  static const String profile       = '/home/profile';

  // ── Sub-pages ─────────────────────────────────────────
  static const String chat       = '/home/team/chat';
  static const String tasks      = '/home/team/tasks';
  static const String taskDetail = '/home/team/tasks/:taskId';
}
