import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceService {
  static final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableContours: true,
      enableLandmarks: true,
      performanceMode: FaceDetectorMode.fast,
    ),
  );

  /// Returns true if at least 1 face is detected
  static Future<bool> detectFace(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);

      final faces = await _faceDetector.processImage(inputImage);

      return faces.isNotEmpty;
    } catch (e) {
      print("Face detection error: $e");
      return false;
    }
  }

  /// IMPORTANT: call this when app closes or service no longer used
  static Future<void> dispose() async {
    await _faceDetector.close();
  }
}
