import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';

import '../providers/activity_provider.dart';
import '../data/models/activity_model.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? controller;
  bool isReady = false;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    initCamera();
  }

  Future<void> initCamera() async {
    try {
      final cameras = await availableCameras();


      final backCamera = cameras.firstWhere(
            (cam) => cam.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      controller = CameraController(
        backCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await controller!.initialize();

      setState(() => isReady = true);
    } catch (e) {
      debugPrint("Camera initialization error: $e");
    }
  }

  Future<void> takePhoto() async {
    if (!isReady || controller == null || !controller!.value.isInitialized) return;

    setState(() => isSaving = true);

    try {

      final permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Location permission denied")));
        return;
      }


      final pos = await Geolocator.getCurrentPosition();

      final file = await controller!.takePicture();
      final imageFile = File(file.path);


      final model = ActivityModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        lat: pos.latitude,
        lng: pos.longitude,
        imagePath: imageFile.path,
        timestamp: DateTime.now().toIso8601String(),
      );


      await Provider.of<ActivityProvider>(context, listen: false)
          .addActivity(model, imageFile);

      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint("Error saving activity: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error capturing activity")),
      );
    } finally {
      setState(() => isSaving = false);
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Capture Activity")),
      body: isReady
          ? Stack(
        children: [
          CameraPreview(controller!),
          if (isSaving)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      )
          : const Center(child: CircularProgressIndicator()),
      floatingActionButton: FloatingActionButton(
        onPressed: isSaving ? null : takePhoto,
        child: const Icon(Icons.camera_alt),
      ),
    );
  }
}
