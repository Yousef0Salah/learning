// ═══════════════════════════════════════════════════════
//  Notification Service — FCM + Local Notifications
// ═══════════════════════════════════════════════════════

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../domain/entities/entities.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin;

  NotificationService() : _plugin = FlutterLocalNotificationsPlugin();

  // ── Initialize ────────────────────────────────────────
  Future<void> init() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    await _requestPermission();
  }

  Future<void> _requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // ── Show Notification ─────────────────────────────────
  Future<void> show({
    required String title,
    required String body,
    required NotificationType type,
    String? payload,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _channelId(type),
      _channelName(type),
      channelDescription: _channelDesc(type),
      importance: Importance.high,
      priority: Priority.high,
      color: _notifColor(type),
      icon: '@mipmap/ic_launcher',
      styleInformation: BigTextStyleInformation(body),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(
      id : DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload, 
    );
  }

  // ── Show Message Notification ─────────────────────────
  Future<void> showMessage({
    required String senderName,
    required String message,
    required String teamId,
  }) async {
    await show(
      title: '💬 رسالة من $senderName',
      body: message,
      type: NotificationType.message,
      payload: 'chat:$teamId',
    );
  }

  // ── Show Task Notification ────────────────────────────
  Future<void> showTaskAssigned({
    required String taskTitle,
    required String assignerName,
    required String taskId,
  }) async {
    await show(
      title: '📋 مهمة جديدة من $assignerName',
      body: taskTitle,
      type: NotificationType.task,
      payload: 'task:$taskId',
    );
  }

  // ── Cancel ────────────────────────────────────────────
  Future<void> cancelAll() async => await _plugin.cancelAll();

  // ── Tap Handler ───────────────────────────────────────
  void _onNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null) return;
    // TODO: Navigate based on payload
    // e.g. 'chat:teamId' → go to chat page
    // e.g. 'task:taskId' → go to task detail
  }

  // ── Helpers ───────────────────────────────────────────
  String _channelId(NotificationType t) {
    switch (t) {
      case NotificationType.message:
        return 'chat_channel';
      case NotificationType.task:
        return 'task_channel';
      case NotificationType.progress:
        return 'progress_channel';
      case NotificationType.system:
        return 'system_channel';
      case NotificationType.team:
        return 'team_channel';
    }
  }

  String _channelName(NotificationType t) {
    switch (t) {
      case NotificationType.message:
        return 'رسائل الفريق';
      case NotificationType.task:
        return 'المهام';
      case NotificationType.progress:
        return 'التقدم';
      case NotificationType.system:
        return 'النظام';
      case NotificationType.team:
        return 'الفريق';
    }
  }

  String _channelDesc(NotificationType t) {
    switch (t) {
      case NotificationType.message:
        return 'إشعارات رسائل الفريق';
      case NotificationType.task:
        return 'إشعارات المهام والتكليفات';
      case NotificationType.progress:
        return 'إشعارات التقدم والإنجازات';
      case NotificationType.system:
        return 'إشعارات النظام';
      case NotificationType.team:
        return 'إشعارات الفريق';
    }
  }

  dynamic _notifColor(NotificationType t) {
    // Return color int
    switch (t) {
      case NotificationType.message:
        return const Object(); // AppColors.accentGreen
      case NotificationType.task:
        return const Object(); // AppColors.primary
      case NotificationType.team:
        return const Object(); // AppColors.secondary
      default:
        return const Object();
    }
  }
}
