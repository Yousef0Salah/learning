import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/datasources/remote/remote_data_sources.dart';
import '../../../data/repositories/repository_impl.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/repositories/repositories.dart';

abstract class NotificationEvent extends Equatable {
  @override List<Object?> get props => [];
}
class NotificationLoadRequested extends NotificationEvent {}
class NotificationMarkAllRead    extends NotificationEvent {}
class NotificationStartPolling   extends NotificationEvent {}
class NotificationStopPolling    extends NotificationEvent {}
class NotificationMarkRead extends NotificationEvent {
  final String notificationId;
  NotificationMarkRead(this.notificationId);
  @override List<Object?> get props => [notificationId];
}
class NotificationReceived extends NotificationEvent {
  final NotificationEntity notification;
  NotificationReceived(this.notification);
  @override List<Object?> get props => [notification.id];
}

abstract class NotificationState extends Equatable {
  @override List<Object?> get props => [];
}
class NotificationInitial extends NotificationState {}
class NotificationLoading extends NotificationState {}
class NotificationLoaded extends NotificationState {
  final List<NotificationEntity> notifications;
  int get unreadCount => notifications.where((n) => !n.isRead).length;
  NotificationLoaded({required this.notifications});
  NotificationLoaded copyWith({List<NotificationEntity>? notifications}) =>
      NotificationLoaded(notifications: notifications ?? this.notifications);
  @override List<Object?> get props => [notifications];
}
class NotificationError extends NotificationState {
  final String message;
  NotificationError(this.message);
  @override List<Object?> get props => [message];
}

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  NotificationRepository? _repo;
  Timer? _pollTimer;

  NotificationBloc() : super(NotificationInitial()) {
    on<NotificationLoadRequested>(_onLoad);
    on<NotificationMarkRead>(_onMarkRead);
    on<NotificationMarkAllRead>(_onMarkAllRead);
    on<NotificationReceived>(_onReceived);
    on<NotificationStartPolling>(_onStartPolling);
    on<NotificationStopPolling>(_onStopPolling);
  }

  Future<NotificationRepository> _getRepo() async {
    if (_repo != null) return _repo!;
    final client = ApiClient();
    _repo = NotificationRepositoryImpl(NotificationRemoteDataSource(client));
    return _repo!;
  }

  Future<void> _onLoad(NotificationLoadRequested e, Emitter<NotificationState> emit) async {
    if (state is! NotificationLoaded) emit(NotificationLoading());
    try {
      final repo   = await _getRepo();
      final notifs = await repo.getAll();
      emit(NotificationLoaded(notifications: notifs));
    } catch (_) {
      if (state is! NotificationLoaded) emit(NotificationLoaded(notifications: []));
    }
  }

  Future<void> _onMarkRead(NotificationMarkRead e, Emitter<NotificationState> emit) async {
    if (state is! NotificationLoaded) return;
    final cur = state as NotificationLoaded;
    final updated = cur.notifications.map((n) => n.id != e.notificationId ? n :
      NotificationEntity(id: n.id, userId: n.userId, type: n.type,
        title: n.title, body: n.body, isRead: true,
        data: n.data, createdAt: n.createdAt)).toList();
    emit(cur.copyWith(notifications: updated));
    try {
      await (await _getRepo()).markRead(e.notificationId);
    } catch (_) { emit(cur); }
  }

  Future<void> _onMarkAllRead(NotificationMarkAllRead e, Emitter<NotificationState> emit) async {
    if (state is! NotificationLoaded) return;
    final cur = state as NotificationLoaded;
    final updated = cur.notifications.map((n) =>
      NotificationEntity(id: n.id, userId: n.userId, type: n.type,
        title: n.title, body: n.body, isRead: true,
        data: n.data, createdAt: n.createdAt)).toList();
    emit(cur.copyWith(notifications: updated));
    try {
      await (await _getRepo()).markAllRead();
    } catch (_) { emit(cur); }
  }

  void _onReceived(NotificationReceived e, Emitter<NotificationState> emit) {
    if (state is NotificationLoaded) {
      final cur = state as NotificationLoaded;
      emit(cur.copyWith(notifications: [e.notification, ...cur.notifications]));
    }
  }

  Future<void> _onStartPolling(NotificationStartPolling e, Emitter<NotificationState> emit) async {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(
      Duration(seconds: AppConstants.notificationPollingSeconds),
      (_) => add(NotificationLoadRequested()),
    );
  }

  Future<void> _onStopPolling(NotificationStopPolling e, Emitter<NotificationState> emit) async {
    _pollTimer?.cancel();
  }

  @override
  Future<void> close() { _pollTimer?.cancel(); return super.close(); }
}
