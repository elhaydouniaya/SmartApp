import 'package:flutter/material.dart';
import 'dart:convert';
//import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  // Ajout d'un ScrollController pour faire défiler automatiquement
  final ScrollController _scrollController = ScrollController(); 
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;
  
  // Utiliser une variable d'état pour le texte (utile pour la validation du bouton)
  String _currentInput = ''; 

  // ⚠️ IMPORTANT :
  // - Si vous utilisez l'ÉMULATEUR ANDROID : "http://10.0.2.2:8000/chat"
  // - Si vous utilisez un NAVIGATEUR WEB : "http://localhost:8000/chat"
  // - Si vous utilisez un TÉLÉPHONE PHYSIQUE : "http://[VOTRE_IP_PC]:8000/chat"
  final String apiUrl = "http://10.0.2.2:8000/chat"; 

  // Fonction pour défiler vers le bas après l'ajout d'un message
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
    if (_controller.text.trim().isEmpty || _isLoading) return; // Utiliser trim() pour ignorer les espaces

    final String userQuestion = _controller.text.trim();
    
    setState(() {
      _messages.add({"role": "user", "content": userQuestion});
      _isLoading = true;
      _currentInput = ''; // Réinitialise l'état pour désactiver le bouton
    });
    
    _controller.clear();
    _scrollToBottom(); // Défilement initial

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "question": userQuestion,
          // Nous faisons une copie de la liste pour éviter les modifications asynchrones
          "history": _messages.where((m) => m['role'] != 'error').toList() 
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        setState(() {
          _messages.add({"role": "assistant", "content": data['reply']});
        });
      } else {
        // Gérer les erreurs de statut HTTP (comme 500 ou 404)
        setState(() {
          final errorMsg = "Erreur serveur HTTP ${response.statusCode}. Détails: ${response.body.substring(0, response.body.length > 100 ? 100 : response.body.length)}";
          _messages.add({"role": "error", "content": errorMsg});
        });
      }
    } catch (e) {
      // Gérer les erreurs de connexion réseau (Timeout, hôte introuvable)
      setState(() {
        _messages.add({"role": "error", "content": "❌ Erreur de connexion. Vérifiez que le serveur Python tourne et que l'URL ('$apiUrl') est correcte."});
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
      _scrollToBottom(); // Défilement après la réponse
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
    // Le statut du bouton est déterminé par le contenu du champ et le statut de chargement
    final bool isSendButtonEnabled = !_isLoading && _currentInput.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aya ChatBot EMSI'),
        backgroundColor: const Color.fromARGB(255, 211, 143, 202),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController, // Utilise le ScrollController
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final role = msg['role'];
                final isUser = role == 'user';
                final isError = role == 'error';

                Color bubbleColor = isError 
                    ? Colors.red[100]! // Couleur pour les erreurs
                    : isUser 
                        ? Colors.purple[100]! 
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
                        color: isError ? Colors.red[800] : Colors.black, // Couleur du texte pour les erreurs
                        fontWeight: isError ? FontWeight.bold : FontWeight.normal
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading) const Padding(
            padding: EdgeInsets.all(8.0),
            child: LinearProgressIndicator(color: Color.fromARGB(255, 155, 92, 136)),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    // Écoute les changements pour mettre à jour l'état du bouton
                    onChanged: (text) {
                      setState(() {
                        _currentInput = text;
                      });
                    },
                    onSubmitted: (_) => isSendButtonEnabled ? _sendMessage() : null, // Envoi avec la touche Entrée
                    decoration: InputDecoration(
                      hintText: 'Posez votre question sur l\'EMSI...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: isSendButtonEnabled 
                      ? const Color.fromARGB(255, 155, 92, 136) 
                      : Colors.grey, // Bouton grisé si désactivé
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: isSendButtonEnabled ? _sendMessage : null, // Active/désactive l'envoi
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