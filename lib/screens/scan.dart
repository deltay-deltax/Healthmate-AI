import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:health_mate_ai/models/skin_analysis.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'package:hive_flutter/hive_flutter.dart';
import 'home.dart';

class ScanScreen extends StatefulWidget {
  @override
  _ScanScreenState createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  File? _imageFile;
  bool _isScanning = false;
  bool _showResult = false;
  String summaryResult = '';
  String recommendation = '';
  double? confidence;

  late Interpreter interpreter;
  final skinTypeLabels = ['Oily', 'Dry', 'Normal'];

  late Box skinAnalysisBox;

  @override
  void initState() {
    super.initState();
    Hive.openBox('skinAnalysis').then((box) {
      skinAnalysisBox = box;
    });
    _loadModel();
  }

  Future<void> _loadModel() async {
    interpreter = await Interpreter.fromAsset(
      'lib/models/skin_type_model.tflite',
    );
  }

  String getRecommendation(String skinType) {
    switch (skinType) {
      case 'Oily':
        return "Oily skin: Use gentle foaming cleansers, oil-free moisturizers, blot excess oil, and avoid overwashing.";
      case 'Dry':
        return "Dry skin: Use rich, fragrance-free moisturizers. Avoid hot water. Apply moisturizer immediately after washing.";
      case 'Normal':
        return "Normal skin: Maintain your gentle cleansing and light moisturizer routine. Don't forget sunscreen.";
      default:
        return "";
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
        _isScanning = true;
        _showResult = false;
      });

      await Future.delayed(Duration(seconds: 1));
      await _runModel(_imageFile!);

      setState(() {
        _isScanning = false;
        _showResult = true;
      });
    }
  }

  Future<void> _runModel(File imageFile) async {
    Uint8List imgBytes = await imageFile.readAsBytes();
    img.Image? oriImage = img.decodeImage(imgBytes);
    if (oriImage == null) {
      setState(() {
        summaryResult = 'Image error';
        confidence = null;
        recommendation = '';
      });
      return;
    }

    const int inputSize = 224;
    img.Image resizedImage = img.copyResize(
      oriImage,
      width: inputSize,
      height: inputSize,
    );

    List<List<List<List<double>>>> input = List.generate(
      1,
      (b) => List.generate(
        inputSize,
        (y) => List.generate(inputSize, (x) {
          final pixel = resizedImage.getPixel(x, y);
          return [pixel.r / 255.0, pixel.g / 255.0, pixel.b / 255.0];
        }),
      ),
    );

    var output = List.filled(3, 0.0).reshape([1, 3]);
    interpreter.run(input, output);

    List<double> probs = output[0];
    int maxIdx = 0;
    double maxProb = probs[0];
    for (int i = 1; i < probs.length; i++) {
      if (probs[i] > maxProb) {
        maxProb = probs[i];
        maxIdx = i;
      }
    }

    final timestamp = DateTime.now();

    setState(() {
      summaryResult =
          "${skinTypeLabels[maxIdx]} (Confidence: ${(maxProb * 100).toStringAsFixed(1)}%)";
      confidence = maxProb;
      recommendation = getRecommendation(skinTypeLabels[maxIdx]);
    });

    // Save to Hive
    if (skinAnalysisBox != null) {
      final skinRes = SkinAnalysisResult(
        skinType: skinTypeLabels[maxIdx],
        confidence: maxProb,
        timestamp: timestamp,
      );
      skinAnalysisBox.add(skinRes.toMap());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Scan Face/Skin'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 120,
                  width: 120,
                  decoration: BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.circular(60),
                  ),
                  child: ClipOval(
                    child: _imageFile == null
                        ? Icon(Icons.face, size: 60, color: Colors.teal)
                        : Image.file(
                            _imageFile!,
                            fit: BoxFit.cover,
                            width: 120,
                            height: 120,
                          ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 24),
            if (_isScanning)
              Column(
                children: [
                  Text(
                    'Scanning and analyzing...',
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 24),
                  LinearProgressIndicator(),
                ],
              ),
            if (_showResult)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Analysis Results',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Skin Type: $summaryResult',
                    style: TextStyle(fontSize: 16),
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Recommendation: $recommendation',
                    style: TextStyle(fontSize: 15, color: Colors.teal[700]),
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {},
                    child: Text('Save to Health Log'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      minimumSize: Size(double.infinity, 48),
                    ),
                  ),
                ],
              ),
            if (!_isScanning && !_showResult)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How to Capture Your Face Photo',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),

                  ...[
                    "Ensure the face is freshly washed, clean, and dry.",
                    "Remove any makeup, glasses, and accessories.",
                    "Take the photo in a well-lit environment with natural light.",
                    "Hold the camera steady and capture the full face straight-on.",
                    "Avoid shadows or objects covering the face.",
                    "Preview the photo before submitting for analysis.",
                  ].map(
                    (step) => Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: Colors.teal,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(step, style: TextStyle(fontSize: 16)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
      bottomNavigationBar: CustomNavBar(selectedIndex: 0),
    );
  }
}
