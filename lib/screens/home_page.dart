import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../chat_page.dart';
import '../fruit_classifier.dart';
import '../general_chat_page.dart';
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Page'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 211, 143, 202),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color:Color.fromARGB(255, 155, 92, 136),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: AssetImage('assets/images/avatar.jpeg'), // Replace with your asset path
                  ),
                  
                  Text(
                    'Aya Elhaydouni',
                    style: TextStyle(
                      color: Colors.white,
                      
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'aya.flutter@gmail.com',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Fruits Classifier'),
              onTap: () {
                Navigator.pop(context);
                if (kIsWeb) {
                  // TFLite n'est pas supporté sur le web
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Fruits Classifier n\'est pas disponible sur le Web. Utilisez l\'application mobile.'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FruitClassifierPage(),
                    ),
                  );
                }
              },
            ),

 ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Chat Bot'),
              onTap: () {
                // Navigate to Home Page
                Navigator.pop(context);
                // 2. Naviguer vers la FruitClassifierPage
    Navigator.push(
      context,
        MaterialPageRoute(builder: (context) => const GeneralChatPage()),
        );
              },
            ),


            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Aya CHATBOT '),
              onTap: () {
                // Navigate to Home Page
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChatPage()),
                );
              },
            ),
            Divider(color: Colors.grey),
            ListTile(
              leading: const Icon(Icons.account_circle),
              title: const Text('Profile'),
              onTap: () {
                // Navigate to Profile Page
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              trailing: const Icon(Icons.arrow_forward),
              title: const Text('Settings'),
              onTap: () {
                // Navigate to Settings Page
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () {
                // Handle logout action
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      body: const Center(
        child: Text(
          'Welcome to the Home Page!',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}

