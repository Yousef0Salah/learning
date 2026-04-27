// ═══════════════════════════════════════════════════════
//  Socket Service — Real-time Chat via WebSocket
// ═══════════════════════════════════════════════════════

import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../constants/app_constants.dart';
import '../../data/models/models.dart';
import '../../domain/entities/entities.dart';

class SocketService {
  IO.Socket? _socket;
  String? _currentTeamId;

  // ── Stream Controllers ────────────────────────────────
  final _messageController  = StreamController<MessageEntity>.broadcast();
  final _typingController   = StreamController<Map<String, dynamic>>.broadcast();
  final _connectController  = StreamController<bool>.broadcast();

  Stream<MessageEntity>          get messageStream  => _messageController.stream;
  Stream<Map<String, dynamic>>   get typingStream   => _typingController.stream;
  Stream<bool>                   get connectStream  => _connectController.stream;

  bool get isConnected => _socket?.connected ?? false;

  // ── Connect ───────────────────────────────────────────
  Future<void> connect({required String token, required String teamId}) async {
    _currentTeamId = teamId;

    _socket = IO.io(
      AppConstants.wsUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .setAuth({'token': token})
          .setQuery({'team_id': teamId})
          .build(),
    );

    _socket!.onConnect((_) {
      _connectController.add(true);
      _socket!.emit('join_team', {'team_id': teamId});
    });

    _socket!.onDisconnect((_) {
      _connectController.add(false);
    });

    _socket!.on('new_message', (data) {
      try {
        final msg = MessageModel.fromJson(Map<String, dynamic>.from(data));
        _messageController.add(msg);
      } catch (_) {}
    });

    _socket!.on('typing', (data) {
      _typingController.add(Map<String, dynamic>.from(data));
    });

    _socket!.onConnectError((err) {
      _connectController.add(false);
    });

    _socket!.connect();
  }

  // ── Send Message ──────────────────────────────────────
  void sendMessage({required String content, String type = 'text'}) {
    if (!isConnected) return;
    _socket!.emit('send_message', {
      'team_id': _currentTeamId,
      'content': content,
      'type': type,
    });
  }

  // ── Typing Indicators ─────────────────────────────────
  void startTyping() {
    if (!isConnected) return;
    _socket!.emit('typing_start', {'team_id': _currentTeamId});
  }

  void stopTyping() {
    if (!isConnected) return;
    _socket!.emit('typing_stop', {'team_id': _currentTeamId});
  }

  // ── Disconnect ────────────────────────────────────────
  Future<void> disconnect() async {
    _socket?.emit('leave_team', {'team_id': _currentTeamId});
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _currentTeamId = null;
  }

  void dispose() {
    disconnect();
    _messageController.close();
    _typingController.close();
    _connectController.close();
  }
}
