import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/entities.dart';
import '../../blocs/chat/chat_bloc.dart';

class ChatPage extends StatefulWidget {
  final String teamId;
  final String teamName;
  const ChatPage({super.key, required this.teamId, required this.teamName});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _showSend = false;

  @override
  void initState() {
    super.initState();
    context.read<ChatBloc>().add(ChatStarted(widget.teamId));
    _msgCtrl.addListener(
        () => setState(() => _showSend = _msgCtrl.text.isNotEmpty));
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    context.read<ChatBloc>().add(ChatStopped());
    super.dispose();
  }

  void _sendMessage() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    context.read<ChatBloc>().add(ChatMessageSent(content: text));
    _msgCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.bgSecondary,
        title: Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: AppColors.bgTertiary,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.accentGreen, width: 1.5)),
            child:
                const Icon(Icons.group, color: AppColors.accentGreen, size: 18),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.teamName,
                style: AppTextStyles.h3.copyWith(fontSize: 15)),
            Row(children: [
              Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(right: 5),
                  decoration: const BoxDecoration(
                      color: AppColors.accentGreen, shape: BoxShape.circle)),
              Text('متصل',
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.accentGreen, fontSize: 11)),
            ]),
          ]),
        ]),
        actions: [
          IconButton(
            icon: const Icon(Icons.task_alt_outlined,
                color: AppColors.terminalGray),
            onPressed: () {},
            tooltip: 'المهام',
          ),
          IconButton(
            icon: const Icon(Icons.info_outline, color: AppColors.terminalGray),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(children: [
        // ── Messages List ─────────────────────────────
        Expanded(
          child: BlocBuilder<ChatBloc, ChatState>(
            builder: (ctx, state) {
              if (state is ChatLoading) {
                return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary));
              }
              if (state is ChatLoaded) {
                if (state.messages.isEmpty) return _buildEmptyChat();
                return ListView.builder(
                  controller: _scrollCtrl,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  reverse: true,
                  itemCount: state.messages.length,
                  itemBuilder: (ctx, i) {
                    final msg = state.messages[i];
                    // TODO: replace hardcoded false with actual currentUser check
                    final isMine = false;
                    return _MessageBubble(message: msg, isMine: isMine);
                  },
                );
              }
              return _buildEmptyChat();
            },
          ),
        ),

        // ── Input Bar ─────────────────────────────────
        _buildInputBar(),
      ]),
    );
  }

  Widget _buildEmptyChat() {
    return Center(
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: AppColors.bgSecondary,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderDefault)),
            child: const Icon(Icons.chat_bubble_outline,
                color: AppColors.terminalGray, size: 40)),
        const SizedBox(height: 16),
        Text('لا توجد رسائل بعد', style: AppTextStyles.bodyMedium),
        const SizedBox(height: 4),
        Text('ابدأ المحادثة مع فريقك', style: AppTextStyles.bodySmall),
      ]),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 10,
        bottom: MediaQuery.of(context).viewInsets.bottom +
            10 +
            MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
          color: AppColors.bgSecondary,
          border: Border(top: BorderSide(color: AppColors.borderDefault))),
      child: Row(children: [
        // Attachment button
        IconButton(
          icon: const Icon(Icons.attach_file,
              color: AppColors.terminalGray, size: 20),
          onPressed: () {},
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        ),
        const SizedBox(width: 8),

        // Text field
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
                color: AppColors.bgTertiary,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderDefault)),
            child: TextField(
              controller: _msgCtrl,
              maxLines: 4,
              minLines: 1,
              textInputAction: TextInputAction.newline,
              style: AppTextStyles.chatMessage,
              decoration: InputDecoration.collapsed(
                  hintText: 'اكتب رسالة...',
                  hintStyle: AppTextStyles.inputHint),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // Send button
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          child: GestureDetector(
            onTap: _showSend ? _sendMessage : null,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                  color: _showSend ? AppColors.primary : AppColors.bgTertiary,
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: _showSend
                          ? AppColors.primary
                          : AppColors.borderDefault)),
              child: Icon(Icons.send,
                  color: _showSend
                      ? AppColors.bgPrimary
                      : AppColors.terminalDimGray,
                  size: 18),
            ),
          ),
        ),
      ]),
    );
  }
}

// ── Message Bubble ────────────────────────────────────
class _MessageBubble extends StatelessWidget {
  final MessageEntity message;
  final bool isMine;
  const _MessageBubble({required this.message, required this.isMine});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMine) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.bgTertiary,
              child: Text(
                  message.senderName.isNotEmpty
                      ? message.senderName[0].toUpperCase()
                      : '?',
                  style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                if (!isMine) ...[
                  Text(message.senderName, style: AppTextStyles.chatSender),
                  const SizedBox(height: 2),
                ],
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.72),
                  decoration: BoxDecoration(
                    color: isMine
                        ? AppColors.chatBubbleSent
                        : AppColors.chatBubbleReceived,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isMine ? 16 : 4),
                      bottomRight: Radius.circular(isMine ? 4 : 16),
                    ),
                    border: Border.all(
                        color: isMine
                            ? AppColors.accentGreen.withOpacity(0.3)
                            : AppColors.borderDefault),
                  ),
                  child:
                      Text(message.content, style: AppTextStyles.chatMessage),
                ),
                const SizedBox(height: 3),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_formatTime(message.sentAt),
                        style: AppTextStyles.chatTime),
                    if (isMine) ...[
                      const SizedBox(width: 4),
                      Icon(
                        Icons.done,
                        size: 12,
                        color: AppColors.terminalDimGray,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (isMine) const SizedBox(width: 8),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

abstract class ChatEvent {}

class ChatConnected extends ChatEvent {
  final String teamId;
  ChatConnected(this.teamId);
}

class ChatDisconnected extends ChatEvent {}

// class ChatMessageSent extends ChatEvent {
//   final String content;
//   ChatMessageSent(String text, {required this.content});
// }
