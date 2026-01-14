import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class GeneralChatPage extends StatefulWidget {
  const GeneralChatPage({super.key});

  @override
  State<GeneralChatPage> createState() => _GeneralChatPageState();
}

class _GeneralChatPageState extends State<GeneralChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;
  String _currentInput = '';

  // 🚀 URL CIBLE : Utilise l'endpoint SANS RAG
  final String apiUrl = kIsWeb
      ? "http://127.0.0.1:8000/chat_general" // 👈 Endpoint généraliste
      : "http://10.0.2.2:8000/chat_general"; // Émulateur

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

  Future<void> _sendMessage() async {
    if (_controller.text.trim().isEmpty || _isLoading) return;

    final String userQuestion = _controller.text.trim();

    setState(() {
      _messages.add({"role": "user", "content": userQuestion});
      _isLoading = true;
      _currentInput = '';
    });

    _controller.clear();
    _scrollToBottom();

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "question": userQuestion,
          "history": _messages.where((m) => m['role'] != 'error').toList()
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        setState(() {
          _messages.add({"role": "assistant", "content": data['reply']});
        });
      } else {
        setState(() {
          final errorMsg = "Erreur serveur HTTP ${response.statusCode}. Détails: ${response.body.substring(0, response.body.length > 100 ? 100 : response.body.length)}";
          _messages.add({"role": "error", "content": errorMsg});
        });
      }
    } catch (e) {
      setState(() {
        _messages.add({"role": "error", "content": "❌ Erreur de connexion. Vérifiez que le serveur Python tourne."});
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
      _scrollToBottom();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isSendButtonEnabled = !_isLoading && _currentInput.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat Général (Non-RAG)'),
        backgroundColor: Colors.lightGreen, // Couleur différente pour distinguer
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final role = msg['role'];
                final isUser = role == 'user';
                final isError = role == 'error';

                Color bubbleColor = isError
                    ? Colors.red[100]!
                    : isUser
                        ? Colors.lightGreen[100]!
                        : Colors.grey[200]!;

                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: bubbleColor,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    child: Text(
                      msg['content']!,
                      style: TextStyle(
                        color: isError ? Colors.red[800] : Colors.black,
                        fontWeight: isError ? FontWeight.bold : FontWeight.normal
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: LinearProgressIndicator(color: Colors.lightGreen),
            ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    onChanged: (text) {
                      setState(() {
                        _currentInput = text;
                      });
                    },
                    onSubmitted: (_) => isSendButtonEnabled ? _sendMessage() : null,
                    decoration: InputDecoration(
                      hintText: 'Posez votre question générale...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: isSendButtonEnabled
                      ? Colors.lightGreen
                      : Colors.grey,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: isSendButtonEnabled ? _sendMessage : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
