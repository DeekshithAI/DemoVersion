import 'package:flutter/material.dart';
import 'package:final_version/core/theme/app_theme.dart';
import 'package:final_version/core/theme/app_text_styles.dart';
import 'package:final_version/features/chat/services/chat_service.dart';
import 'package:final_version/shared/widgets/chat_bubble.dart';
import 'package:final_version/l10n/app_localizations.dart';

class ChatConversationScreen extends StatefulWidget {
  final String conversationId;

  const ChatConversationScreen({super.key, required this.conversationId});

  @override
  State<ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen> {
  final ChatService _chatService = ChatService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isSending = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String message) async {
    if (message.trim().isEmpty || _isSending) return;

    final userMessage = {
      'message': message,
      'isUser': true,
      'timestamp': DateTime.now(),
    };

    setState(() {
      _messages.add(userMessage);
      _messageController.clear();
      _isSending = true;
    });

    _scrollToBottom();

    try {
      final l10n = AppLocalizations.of(context)!;
      final response = await _chatService.sendMessage(
        conversationId: widget.conversationId,
        message: message,
      );

      final botMessage = {
        'message': response['response'] ?? l10n.noResponse,
        'isUser': false,
        'timestamp': DateTime.now(),
      };

      setState(() {
        _messages.add(botMessage);
        _isSending = false;
      });

      _scrollToBottom();
    } catch (e) {
      setState(() {
        _isSending = false;
      });
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${l10n.failedToSendMessage}: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleQuickReply(String message) {
    _sendMessage(message);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.colorBg,
      appBar: AppBar(
        backgroundColor: AppColors.colorPrimary,
        foregroundColor: Colors.white,
        title: Text(l10n.aiAssistant),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      return ChatBubble(
                        message: message['message'],
                        isUser: message['isUser'],
                        timestamp: message['timestamp'],
                      );
                    },
                  ),
          ),
          if (_isSending) _buildTypingIndicator(),
          if (_messages.isEmpty) _buildQuickReplies(),
          _buildMessageComposer(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.chat, size: 64, color: AppColors.iconGray),
          const SizedBox(height: 16),
          Text(l10n.startConversation, style: AppTextStyles.h3),
          const SizedBox(height: 8),
          Text(l10n.askAnything, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.colorCard,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.colorPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context)!.aiIsTyping,
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickReplies() {
    final l10n = AppLocalizations.of(context)!;
    final quickReplies = [
      l10n.quickReplyDisease,
      l10n.quickReplyFertilizers,
      l10n.quickReplyPrevention,
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: quickReplies.map((reply) {
          return ActionChip(
            label: Text(reply),
            backgroundColor: AppColors.colorCard,
            labelStyle: AppTextStyles.bodySmall.copyWith(
              color: AppColors.colorPrimary,
            ),
            side: BorderSide(color: AppColors.colorPrimary, width: 1),
            onPressed: () => _handleQuickReply(reply),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMessageComposer() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.colorCard,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.typeMessage,
                hintStyle: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.iconGray,
                ),
                filled: true,
                fillColor: AppColors.colorBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: _sendMessage,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.colorPrimary,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: _isSending
                  ? null
                  : () => _sendMessage(_messageController.text),
            ),
          ),
        ],
      ),
    );
  }
}
