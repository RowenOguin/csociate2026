import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../widgets/camera_widget.dart';
import '../services/api.dart';

class FaceLoginScreen extends StatefulWidget {
  const FaceLoginScreen({super.key});

  @override
  State<FaceLoginScreen> createState() => _FaceLoginScreenState();
}

class _FaceLoginScreenState extends State<FaceLoginScreen> {
  bool loading = false;

  Future<void> loginWithFace(String path) async {
    setState(() => loading = true);

    try {
      final request = http.MultipartRequest(
        "POST",
        Uri.parse("${ApiService.baseUrl}face_login.php"),
      );

      request.files.add(
        await http.MultipartFile.fromPath("face", path),
      );

      final res = await request.send();
      final body = await res.stream.bytesToString();

      final data = jsonDecode(body);

      if (data["status"] == "success") {
        final user = data["user"];

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Welcome ${user['name']}")),
        );

        // 👉 TODO: SAVE SESSION HERE

        Navigator.pushReplacementNamed(context, "/home");
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Face not recognized")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Face Login")),
      body: Column(
        children: [
          CameraWidget(onCapture: loginWithFace),
          if (loading)
            const Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}
