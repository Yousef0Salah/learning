// ═══════════════════════════════════════════════════════
//  Chat Polling Service
//  Backend uses polling (not WebSocket yet — in roadmap)
//  Poll every 3 seconds for new messages (matches web app)
// ═══════════════════════════════════════════════════════

import 'dart:async';
import '../constants/app_constants.dart';
import '../../data/datasources/remote/remote_data_sources.dart';
import '../../domain/entities/entities.dart';

class ChatPollingService {
  final ChatRemoteDataSource _remote;
  Timer? _timer;
  DateTime? _lastFetch;
  String? _currentTeamId;

  final _messageController = StreamController<List<MessageEntity>>.broadcast();
  Stream<List<MessageEntity>> get messageStream => _messageController.stream;

  ChatPollingService(this._remote);

  void startPolling(String teamId) {
    _currentTeamId = teamId;
    _lastFetch = null;

    // Fetch immediately on connect
    _fetchNewMessages();

    // Then poll every 3 seconds (matches web app behavior)
    _timer = Timer.periodic(
      Duration(seconds: AppConstants.chatPollingSeconds),
      (_) => _fetchNewMessages(),
    );
  }

  void stopPolling() {
    _timer?.cancel();
    _timer = null;
    _currentTeamId = null;
    _lastFetch = null;
  }

  Future<void> _fetchNewMessages() async {
    if (_currentTeamId == null) return;
    try {
      final messages = await _remote.getMessages(
        teamId: _currentTeamId!,
        since: _lastFetch,
      );
      if (messages.isNotEmpty) {
        _lastFetch = messages.first.sentAt;
        _messageController.add(messages);
      }
    } catch (_) {
      // Silent fail — will retry on next tick
    }
  }

  void dispose() {
    stopPolling();
    _messageController.close();
  }
}
