import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CameraWidget extends StatefulWidget {
  final Function(String imagePath) onCapture;

  const CameraWidget({super.key, required this.onCapture});

  @override
  State<CameraWidget> createState() => _CameraWidgetState();
}

class _CameraWidgetState extends State<CameraWidget> {
  CameraController? controller;
  List<CameraDescription>? cameras;

  CameraLensDirection currentDirection = CameraLensDirection.front;

  bool isInitialized = false;

  @override
  void initState() {
    super.initState();
    initCamera();
  }

  // ================= INIT CAMERA =================
  Future<void> initCamera() async {
    try {
      cameras = await availableCameras();
      await startCamera(currentDirection);
    } catch (e) {
      debugPrint("Camera error: $e");
    }
  }

  // ================= START CAMERA =================
  Future<void> startCamera(CameraLensDirection direction) async {
    final camera = cameras!.firstWhere(
      (c) => c.lensDirection == direction,
      orElse: () => cameras!.first,
    );

    controller?.dispose();

    controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await controller!.initialize();

    if (!mounted) return;

    setState(() {
      isInitialized = true;
      currentDirection = direction;
    });
  }

  // ================= SWITCH CAMERA =================
  Future<void> switchCamera() async {
    if (cameras == null) return;

    final newDirection = currentDirection == CameraLensDirection.front
        ? CameraLensDirection.back
        : CameraLensDirection.front;

    await startCamera(newDirection);
  }

  // ================= CAPTURE =================
  Future<void> captureImage() async {
    if (controller == null || !controller!.value.isInitialized) return;

    final image = await controller!.takePicture();
    widget.onCapture(image.path);
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    if (!isInitialized || controller == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        AspectRatio(
          aspectRatio: controller!.value.aspectRatio,
          child: CameraPreview(controller!),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: captureImage,
                icon: const Icon(Icons.camera_alt),
                label: const Text("Capture"),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: switchCamera,
                icon: const Icon(Icons.cameraswitch),
                label: Text(
                  currentDirection == CameraLensDirection.front
                      ? "Front"
                      : "Back",
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
