import 'package:flutter/material.dart';
import 'package:dash_chat_2/dash_chat_2.dart';
import '../services/gemini_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final GeminiService _geminiService = GeminiService();
  final ChatUser _user = ChatUser(id: "1", firstName: "You");
  final ChatUser _ai = ChatUser(id: "2", firstName: "AI");

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final maxWidth = isMobile ? double.infinity : 800.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gemini Chat',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: DashChat(
            currentUser: _user,
            onSend: (ChatMessage chatMessage) async {
              setState(() {
                _messages.insert(0, chatMessage);
                _isLoading = true;
              });

              try {
                final response = await _geminiService.sendMessage(
                  chatMessage.text,
                );
                setState(() {
                  _messages.insert(
                    0,
                    ChatMessage(
                      text: response,
                      user: _ai,
                      createdAt: DateTime.now(),
                    ),
                  );
                  _isLoading = false;
                });
              } catch (e) {
                setState(() {
                  _messages.insert(
                    0,
                    ChatMessage(
                      text: 'Error: ${e.toString()}',
                      user: _ai,
                      createdAt: DateTime.now(),
                    ),
                  );
                  _isLoading = false;
                });
              }
            },
            messages: _messages,
            inputOptions: InputOptions(
              sendButtonBuilder: (onSend) {
                return IconButton(
                  onPressed: _isLoading ? null : onSend,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                );
              },
            ),
            messageOptions: MessageOptions(
              currentUserContainerColor: Theme.of(context).colorScheme.primary,
              containerColor: Colors.grey[300]!,
              textColor: Colors.black87,
              currentUserTextColor: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
