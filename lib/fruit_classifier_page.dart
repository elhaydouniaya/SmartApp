import 'dart:io';
import 'package:flutter/material.dart'; 
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;

// Extension nécessaire pour gérer la sortie du modèle (reshape)
extension Reshape on List<dynamic> {
  List<List<double>> reshape(List<int> newShape) {
    if (newShape.length != 2 || newShape[0] != 1) {
      throw Exception("Seul le reshape [1, n] est géré ici.");
    }
    final flatList = this.cast<double>();
    return [flatList];
  }
}

class FruitClassifierPage extends StatefulWidget {
  const FruitClassifierPage({super.key});

  @override
  State<FruitClassifierPage> createState() => _FruitClassifierPageState();
}

class _FruitClassifierPageState extends State<FruitClassifierPage> {
  static const int inputSize = 32; 
  static const int numClasses = 3; 

  Interpreter? _interpreter;
  List<String> _labels = [];
  File? _image;
  String _prediction = 'Choisissez une image de fruit (Galerie ou Caméra)';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadModel();
  }
  
  // 1. Chargement du modèle TFLite et des labels
  Future<void> _loadModel() async {
    setState(() { _loading = true; });
    try {
      // ** CORRECTION APPLIQUÉE : Utilisation du chemin 'assets/' **
      final labelData = await rootBundle.loadString('assets/labels.txt');
      _labels = labelData.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

      // ** CORRECTION APPLIQUÉE : Utilisation du chemin 'assets/' **
      _interpreter = await Interpreter.fromAsset('assets/model.tflite');
      print('Modèle TFLite chargé avec succès. Labels trouvés: ${_labels.length}');
      
      if (_interpreter!.getOutputTensor(0).shape[1] != numClasses) {
        throw Exception("La taille de sortie du modèle est incorrecte.");
      }
      
    } catch (e) {
      print('Erreur lors du chargement: $e');
      setState(() { _prediction = 'Erreur: Impossible de charger le modèle ou les labels.'; });
    } finally {
      setState(() { 
        _loading = false; 
        if (_interpreter != null && _labels.isNotEmpty) {
           _prediction = 'Modèle prêt ! Choisissez une image.';
        }
      });
    }
  }

  // 2. Sélection de l'image (Galerie ou Caméra)
  Future<void> _pickImage(ImageSource source) async {
    if (_interpreter == null || _loading) {
      if (_interpreter == null) {
         setState(() { _prediction = 'Veuillez attendre le chargement du modèle.'; });
      }
      return;
    }
    
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _loading = true;
        _image = File(pickedFile.path);
        _prediction = 'Classification en cours...';
      });
      await _classifyImage(_image!);
      setState(() { _loading = false; });
    } else {
      setState(() { 
         if (_image == null) {
            _prediction = 'Choisissez une image de fruit (Galerie ou Caméra)';
         } else {
            _prediction = 'Appuyez pour reclasser ou changer d\'image.';
         }
      });
    }
  }

  // 3. Préparation de l'image et Inférence TFLite
  Future<void> _classifyImage(File image) async {
    final imageBytes = await image.readAsBytes();
    img.Image? originalImage = img.decodeImage(imageBytes);

    if (originalImage == null) {
      setState(() { _prediction = 'Erreur: Impossible de décoder l\'image.'; });
      return;
    }

    img.Image resizedImage = img.copyResize(originalImage, width: inputSize, height: inputSize);

    var input = List.generate(1, (i) => List.generate(inputSize, (j) => 
      List.generate(inputSize, (k) => [0.0, 0.0, 0.0])));

    // Normalisation: 0-255 à 0.0-1.0
    for (var y = 0; y < inputSize; y++) {
      for (var x = 0; x < inputSize; x++) {
        final pixel = resizedImage.getPixel(x, y);
        input[0][y][x][0] = img.getRed(pixel) / 255.0; 
        input[0][y][x][1] = img.getGreen(pixel) / 255.0; 
        input[0][y][x][2] = img.getBlue(pixel) / 255.0;
      }
    }
    
    var output = List.filled(1 * numClasses, 0.0).reshape([1, numClasses]); 

    try {
      _interpreter!.run(input, output);
    } catch (e) {
      print('Erreur lors de l\'exécution du modèle: $e');
      setState(() { _prediction = 'Erreur d\'inférence TFLite.'; });
      return;
    }
    
    // 4. Post-traitement (Trouver l'indice de la meilleure prédiction)
    var outputList = output[0];
    int maxIndex = 0;
    double maxValue = outputList[0];
    
    for (int i = 1; i < outputList.length; i++) {
      if (outputList[i] > maxValue) {
        maxValue = outputList[i];
        maxIndex = i;
      }
    }
    
    // Afficher le résultat
    setState(() {
      if (maxIndex < _labels.length) {
        final confidence = (maxValue * 100).toStringAsFixed(2);
        _prediction = 'Résultat: ${_labels[maxIndex].toUpperCase()} (${confidence}%)';
      } else {
        _prediction = 'Prédiction Inconnue.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fruits CNN Classifier'),
        backgroundColor: const Color.fromARGB(255, 211, 143, 202),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Affichage de l'image sélectionnée
              Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: _image == null
                    ? const Center(child: Text('Sélectionnez une image', textAlign: TextAlign.center))
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(_image!, fit: BoxFit.cover)
                      ),
              ),
              const SizedBox(height: 30),
              // Indicateur de chargement et texte de prédiction
              _loading && _image != null
                  ? const CircularProgressIndicator(color: Color.fromARGB(255, 155, 92, 136))
                  : Text(
                      _prediction,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
              const SizedBox(height: 40),
              // Boutons pour choisir l'image
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: _loading ? null : () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Caméra'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 155, 92, 136),
                        foregroundColor: Colors.white
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _loading ? null : () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galerie'),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 155, 92, 136),
                        foregroundColor: Colors.white
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}