import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:photo_manager/photo_manager.dart';

import '../core/image_store.dart';
import '../widgets/camera_controls.dart';
import 'gallery_screen.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? controller;
  List<CameraDescription> cameras = [];

  bool flashOn = false;
  bool frontCamera = false;

  @override
  void initState() {
    super.initState();
    initCamera();
  }

  Future<void> initCamera() async {
    cameras = await availableCameras();
    await startCamera();
  }

  Future<void> startCamera() async {
    final selectedCamera = cameras.firstWhere(
      (cam) => frontCamera
          ? cam.lensDirection == CameraLensDirection.front
          : cam.lensDirection == CameraLensDirection.back,
    );

    controller = CameraController(
      selectedCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );

    await controller!.initialize();
    setState(() {});
  }

  Future<void> switchCamera() async {
    frontCamera = !frontCamera;
    await controller?.dispose();
    await startCamera();
  }

  Future<void> toggleFlash() async {
    flashOn = !flashOn;
    await controller!.setFlashMode(
      flashOn ? FlashMode.torch : FlashMode.off,
    );
    setState(() {});
  }

  
  Future<void> captureImage() async {
  if (controller == null || !controller!.value.isInitialized) return;

  final image = await controller!.takePicture();
  final file = File(image.path);

  await PhotoManager.editor.saveImage(
    await file.readAsBytes(),
    filename: "${DateTime.now().millisecondsSinceEpoch}.jpg",
  );

  await ImageStore.add(image.path);
}



  @override
  Widget build(BuildContext context) {
    if (controller == null || !controller!.value.isInitialized) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          /// CAMERA PREVIEW
          CameraPreview(controller!),

          /// CAMERA CONTROLS UI
          CameraControls(
            flashOn: flashOn,
            onFlash: toggleFlash,
            onCapture: captureImage,
            onSwitch: switchCamera,
            onGallery: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GalleryScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
