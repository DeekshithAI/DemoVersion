import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:final_version/core/theme/app_theme.dart';
import 'package:final_version/l10n/app_localizations.dart';

import '../services/chat_service.dart';

class SarvamChatScreen extends StatefulWidget {
  const SarvamChatScreen({super.key});

  @override
  State<SarvamChatScreen> createState() => _SarvamChatScreenState();
}

class _SarvamChatScreenState extends State<SarvamChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [];
  final ChatService _chatService = ChatService();
  bool _isLoading = false;
  late stt.SpeechToText _speech;
  bool _isListening = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  void _scrollToBottom() {
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    setState(() {
      _messages.add({'type': 'user', 'message': message});
      _isLoading = true;
    });

    _messageController.clear();
    _scrollToBottom();

    try {
      final lang = Localizations.localeOf(context).languageCode;
      final response = await _chatService.sendSarvamMessage(
        message: message,
        lang: lang,
      );

      setState(() {
        _messages.add({'type': 'bot', 'message': response});
        _isLoading = false;
      });

      _scrollToBottom();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${l10n.errorOccurred}: $e')));
      }
    }
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }

    final hasSpeech = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          setState(() => _isListening = false);
        }
      },
      onError: (error) {
        setState(() => _isListening = false);
        if (mounted) {
          final l10n = AppLocalizations.of(context)!;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${l10n.errorOccurred}: ${error.errorMsg}')),
          );
        }
      },
    );

    if (!hasSpeech) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Microphone permission denied')),
        );
      }
      return;
    }

    // Try locale mapping (best-effort)
    final lang = Localizations.localeOf(context).languageCode.toLowerCase();
    String? localeId;
    try {
      final locales = await _speech.locales();
      if (lang == 'kn') {
        localeId = locales
            .firstWhere(
              (l) => l.localeId.toLowerCase().startsWith('kn'),
              orElse: () => locales.first,
            )
            .localeId;
      } else {
        localeId = locales
            .firstWhere(
              (l) => l.localeId.toLowerCase().startsWith('en'),
              orElse: () => locales.first,
            )
            .localeId;
      }
    } catch (_) {}

    setState(() => _isListening = true);
    await _speech.listen(
      localeId: localeId,
      onResult: (result) {
        setState(() {
          _messageController.text = result.recognizedWords;
          _messageController.selection = TextSelection.fromPosition(
            TextPosition(offset: _messageController.text.length),
          );
        });
      },
      listenMode: stt.ListenMode.confirmation,
      partialResults: true,
    );
  }

  Widget _buildMessage(Map<String, String> message) {
    final isUser = message['type'] == 'user';
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.fromLTRB(isUser ? 64 : 8, 4, isUser ? 8 : 64, 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isUser ? AppColors.colorPrimary : AppColors.colorCard,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          message['message']!,
          style: TextStyle(
            color: isUser ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.colorBg,
      appBar: AppBar(
        title: Text(l10n.appTitle),
        backgroundColor: AppColors.colorPrimary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) => _buildMessage(_messages[index]),
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
            ),
          Container(
            padding: const EdgeInsets.all(8),
            color: AppColors.colorCard,
            child: Row(
              children: [
                IconButton(
                  onPressed: _toggleListening,
                  icon: Icon(_isListening ? Icons.stop : Icons.mic),
                  color: AppColors.colorPrimary,
                  tooltip: 'Speak',
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: l10n.chatPlaceholder,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: _sendMessage,
                  backgroundColor: AppColors.colorPrimary,
                  child: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
