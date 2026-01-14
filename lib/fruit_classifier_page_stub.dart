import 'package:flutter/material.dart';

/// Stub pour FruitClassifierPage sur le web
/// TFLite n'est pas compatible avec les navigateurs web
class FruitClassifierPage extends StatelessWidget {
  const FruitClassifierPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fruits CNN Classifier'),
        backgroundColor: const Color.fromARGB(255, 211, 143, 202),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.warning_amber_rounded, size: 80, color: Colors.orange),
            SizedBox(height: 20),
            Text(
              'Non disponible sur le Web',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Le classificateur de fruits utilise TensorFlow Lite qui n\'est pas compatible avec les navigateurs web.\n\nVeuillez utiliser l\'application sur Android ou iOS.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
