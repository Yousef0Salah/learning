// ═══════════════════════════════════════════════════════
//  Chat BLoC — Polling every 3s (matches web app)
// ═══════════════════════════════════════════════════════

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/network/api_client.dart';
import '../../../core/services/chat_polling_service.dart';
import '../../../data/datasources/remote/remote_data_sources.dart';
import '../../../data/repositories/repository_impl.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/repositories/repositories.dart';

// ── Events ────────────────────────────────────────────
abstract class ChatEvent extends Equatable {
  @override List<Object?> get props => [];
}

class ChatStarted extends ChatEvent {
  final String teamId;
  ChatStarted(this.teamId);
  @override List<Object?> get props => [teamId];
}

class ChatStopped extends ChatEvent {}

class ChatNewMessagesReceived extends ChatEvent {
  final List<MessageEntity> messages;
  ChatNewMessagesReceived(this.messages);
  @override List<Object?> get props => [messages.length];
}

class ChatMessageSent extends ChatEvent {
  final String content;
  final MessageType type;
  ChatMessageSent({required this.content, this.type = MessageType.text});
  @override List<Object?> get props => [content];
}

class ChatMessageDeleted extends ChatEvent {
  final String messageId;
  ChatMessageDeleted(this.messageId);
  @override List<Object?> get props => [messageId];
}

// ── States ────────────────────────────────────────────
abstract class ChatState extends Equatable {
  @override List<Object?> get props => [];
}

class ChatInitial extends ChatState {}
class ChatLoading extends ChatState {}

class ChatLoaded extends ChatState {
  final List<MessageEntity> messages;
  final String teamId;
  final bool isSending;
  final int unreadCount;

  ChatLoaded({
    required this.messages,
    required this.teamId,
    this.isSending = false,
    this.unreadCount = 0,
  });

  ChatLoaded copyWith({
    List<MessageEntity>? messages,
    bool? isSending,
    int? unreadCount,
  }) => ChatLoaded(
    messages:    messages    ?? this.messages,
    teamId:      teamId,
    isSending:   isSending   ?? this.isSending,
    unreadCount: unreadCount ?? this.unreadCount,
  );

  @override List<Object?> get props =>
      [messages, teamId, isSending, unreadCount];
}

class ChatError extends ChatState {
  final String message;
  ChatError(this.message);
  @override List<Object?> get props => [message];
}

// ── BLoC ──────────────────────────────────────────────
class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatRepository? _repo;
  ChatPollingService? _polling;
  StreamSubscription? _pollingSub;
  String? _currentTeamId;

  ChatBloc() : super(ChatInitial()) {
    on<ChatStarted>(_onStarted);
    on<ChatStopped>(_onStopped);
    on<ChatNewMessagesReceived>(_onNewMessages);
    on<ChatMessageSent>(_onSent);
    on<ChatMessageDeleted>(_onDeleted);
  }

  ChatRepository _getRepo() {
    final client = ApiClient();
    _repo ??= ChatRepositoryImpl(ChatRemoteDataSource(client));
    return _repo!;
  }

  Future<void> _onStarted(ChatStarted e, Emitter<ChatState> emit) async {
    emit(ChatLoading());
    _currentTeamId = e.teamId;

    try {
      // 1. Load history first
      final history = await _getRepo().getMessages(teamId: e.teamId);
      emit(ChatLoaded(messages: history, teamId: e.teamId));

      // 2. Start polling for new messages every 3s
      final remote   = ChatRemoteDataSource(ApiClient());
      _polling       = ChatPollingService(remote);
      _pollingSub?.cancel();
      _pollingSub    = _polling!.messageStream.listen((newMsgs) {
        add(ChatNewMessagesReceived(newMsgs));
      });
      _polling!.startPolling(e.teamId);
    } catch (_) {
      emit(ChatError('فشل تحميل المحادثة'));
    }
  }

  Future<void> _onStopped(ChatStopped e, Emitter<ChatState> emit) async {
    _polling?.stopPolling();
    await _pollingSub?.cancel();
    _polling     = null;
    _pollingSub  = null;
    _currentTeamId = null;
    emit(ChatInitial());
  }

  void _onNewMessages(
      ChatNewMessagesReceived e, Emitter<ChatState> emit) {
    if (state is! ChatLoaded) return;
    final cur = state as ChatLoaded;
    // Merge and deduplicate by id, keep sorted oldest→newest
    final merged = {...cur.messages, ...e.messages}
        .toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
    emit(cur.copyWith(
      messages:    merged,
      unreadCount: cur.unreadCount + e.messages.length,
    ));
  }

  Future<void> _onSent(ChatMessageSent e, Emitter<ChatState> emit) async {
    if (state is! ChatLoaded || _currentTeamId == null) return;
    final cur = state as ChatLoaded;
    emit(cur.copyWith(isSending: true));
    try {
      await _getRepo().sendMessage(
        teamId:  _currentTeamId!,
        content: e.content,
        type:    e.type,
      );
      emit(cur.copyWith(isSending: false));
      // Polling will pick up the new message on next tick
    } catch (_) {
      emit(cur.copyWith(isSending: false));
    }
  }

  Future<void> _onDeleted(ChatMessageDeleted e, Emitter<ChatState> emit) async {
    if (state is! ChatLoaded || _currentTeamId == null) return;
    final cur     = state as ChatLoaded;
    final updated = cur.messages.where((m) => m.id != e.messageId).toList();
    emit(cur.copyWith(messages: updated));
    try {
      await _getRepo().markAsRead(e.messageId); // reuse for delete TODO
    } catch (_) {
      emit(cur); // rollback
    }
  }

  @override
  Future<void> close() {
    _polling?.dispose();
    _pollingSub?.cancel();
    return super.close();
  }
}
