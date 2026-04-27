import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/entities.dart';
import '../../blocs/notification/notification_bloc.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: [
          TextButton(
            onPressed: () => context.read<NotificationBloc>().add(NotificationMarkAllRead()),
            child: Text('تحديد الكل كمقروء',
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary)),
          ),
        ],
      ),
      body: BlocBuilder<NotificationBloc, NotificationState>(
        builder: (ctx, state) {
          if (state is NotificationLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (state is NotificationLoaded) {
            if (state.notifications.isEmpty) return _buildEmpty();
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: state.notifications.length,
              separatorBuilder: (_, __) => const Divider(color: AppColors.borderDefault, height: 1),
              itemBuilder: (ctx, i) => _NotifTile(
                notif: state.notifications[i],
                onTap: () => ctx.read<NotificationBloc>().add(
                  NotificationMarkRead(state.notifications[i].id)),
              ),
            );
          }
          return _buildEmpty();
        },
      ),
    );
  }

  Widget _buildEmpty() => Center(
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.bgSecondary, shape: BoxShape.circle,
          border: Border.all(color: AppColors.borderDefault)),
        child: const Icon(Icons.notifications_none, color: AppColors.terminalGray, size: 40)),
      const SizedBox(height: 16),
      Text('لا توجد إشعارات', style: AppTextStyles.bodyMedium),
      const SizedBox(height: 4),
      Text('ستظهر هنا إشعارات المهام والرسائل', style: AppTextStyles.bodySmall),
    ]),
  );
}

class _NotifTile extends StatelessWidget {
  final NotificationEntity notif;
  final VoidCallback onTap;
  const _NotifTile({required this.notif, required this.onTap});

  IconData get _icon {
    switch (notif.type) {
      case 'message':  return Icons.chat_bubble_outline;
      case 'task':     return Icons.task_alt_outlined;
      case 'progress': return Icons.trending_up;
      case 'system':   return Icons.info_outline;
      default:         return Icons.notifications;
    }
  }

  Color get _color {
    switch (notif.type) {
      case 'message':  return AppColors.accentGreen;
      case 'task':     return AppColors.primary;
      case 'progress': return AppColors.terminalCyan;
      case 'system':   return AppColors.terminalGray;
      default:         return AppColors.terminalGray;
    }
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1)  return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inHours < 24)   return 'منذ ${diff.inHours} ساعة';
    return 'منذ ${diff.inDays} يوم';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        color: notif.isRead ? Colors.transparent : AppColors.primaryGlow.withOpacity(0.3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _color.withOpacity(0.12), shape: BoxShape.circle,
              border: Border.all(color: _color.withOpacity(0.3))),
            child: Icon(_icon, color: _color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(notif.title,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: notif.isRead ? FontWeight.w400 : FontWeight.w700,
                  color: notif.isRead ? AppColors.terminalGray : AppColors.terminalWhite))),
              if (!notif.isRead)
                Container(width: 8, height: 8, margin: const EdgeInsets.only(right: 4),
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
            ]),
            const SizedBox(height: 3),
            Text(notif.body, style: AppTextStyles.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(_timeAgo(notif.createdAt),
              style: AppTextStyles.chatTime.copyWith(fontSize: 11)),
          ])),
        ]),
      ),
    );
  }
}
