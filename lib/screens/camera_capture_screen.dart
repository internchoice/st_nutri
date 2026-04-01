import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:tflite/tflite.dart';

class CameraCaptureScreen extends StatefulWidget {
  const CameraCaptureScreen({Key? key}) : super(key: key);

  @override
  _CameraCaptureScreenState createState() => _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends State<CameraCaptureScreen> {
  CameraController? _cameraController;
  late List<CameraDescription> cameras;
  bool isCameraInitialized = false;
  XFile? capturedImage;
  List? _recognitions;

  @override
  void initState() {
    super.initState();
    initCamera();
    loadModel();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    Tflite.close();
    super.dispose();
  }

  /// Initialize camera
  Future<void> initCamera() async {
    cameras = await availableCameras();
    _cameraController = CameraController(
      cameras[0], // Rear camera
      ResolutionPreset.high,
    );
    await _cameraController!.initialize();
    setState(() => isCameraInitialized = true);
  }

  /// Load TFLite Model
  Future<void> loadModel() async {
    String? res = await Tflite.loadModel(
      model: "assets/model/food_model.tflite",
      labels: "assets/model/labels.txt",
    );
    print("TFLite Model loaded: $res");
  }

  /// Capture image and run ML detection
  Future<void> takePictureAndDetect() async {
    if (!_cameraController!.value.isInitialized) return;

    XFile image = await _cameraController!.takePicture();
    setState(() {
      capturedImage = image;
      _recognitions = null;
    });

    var predictions = await Tflite.runModelOnImage(
      path: image.path,
      numResults: 3,
      threshold: 0.5,
    );

    setState(() {
      _recognitions = predictions;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Capture Food & Detect")),
      body: isCameraInitialized
          ? Column(
        children: [
          // Live Camera Preview
          Expanded(child: CameraPreview(_cameraController!)),

          const SizedBox(height: 10),

          // Capture Button
          ElevatedButton(
            onPressed: takePictureAndDetect,
            child: const Text("Capture & Detect"),
          ),

          const SizedBox(height: 10),

          // Preview Captured Image
          if (capturedImage != null)
            Image.file(File(capturedImage!.path), height: 200),

          const SizedBox(height: 10),

          // Display Prediction Results
          if (_recognitions != null)
            ..._recognitions!.map((res) {
              return Text(
                "${res['label']} — ${(res['confidence'] * 100).toStringAsFixed(0)}%",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              );
            }).toList(),
        ],
      )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
