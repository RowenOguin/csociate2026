import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';

import '../services/api.dart';
import '../screens/face_service.dart';
import '../widgets/camera_widget.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();      // ✅ ADDED
  final addressController = TextEditingController();    // ✅ ADDED
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  String? faceImagePath;
  bool isFaceValid = false;
  bool isLoading = false;

  bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
    );
    return emailRegex.hasMatch(email);
  }

  Future<String> compressImage(String path) async {
    try {
      final file = File(path);
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) return path;

      final resized = img.copyResize(image, width: 800);
      final compressed = img.encodeJpg(resized, quality: 80);

      final compressedPath =
          "${file.parent.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg";

      final compressedFile = File(compressedPath);
      await compressedFile.writeAsBytes(compressed);

      return compressedPath;
    } catch (e) {
      debugPrint("Compression error: $e");
      return path;
    }
  }

  Future<void> handleCapture(String path) async {
    if (!mounted) return;

    setState(() => isLoading = true);

    try {
      final compressedPath = await compressImage(path);
      final hasFace = await FaceService.detectFace(compressedPath);

      if (!mounted) return;

      setState(() {
        faceImagePath = compressedPath;
        isFaceValid = hasFace;
      });

      if (!hasFace) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No face detected! Try again.")),
        );
      }
    } catch (e) {
      debugPrint("Face error: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> registerUser() async {
    final email = emailController.text.trim();

    if (!isValidEmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid email address")),
      );
      return;
    }

    if (passwordController.text != confirmController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Passwords do not match")),
      );
      return;
    }

    if (!isFaceValid || faceImagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Face is required!")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final request = http.MultipartRequest(
        "POST",
        Uri.parse("${ApiService.baseUrl}register.php"),
      );

      request.fields["name"] = nameController.text.trim();
      request.fields["email"] = email;
      request.fields["phone"] = phoneController.text.trim();       // ✅ ADDED
      request.fields["address"] = addressController.text.trim();   // ✅ ADDED
      request.fields["password"] = passwordController.text.trim();

      request.files.add(
        await http.MultipartFile.fromPath("face", faceImagePath!),
      );

      final response = await request.send().timeout(
        const Duration(seconds: 20),
      );

      final resBody = await response.stream.bytesToString();

      dynamic data;

      try {
        data = jsonDecode(resBody);
      } catch (e) {
        throw Exception("Invalid JSON from server");
      }

      if (data["status"] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Registration Successful")),
        );

        await sendRegistrationEmail(email, nameController.text.trim());

        if (mounted) Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Registration failed")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Connection error: $e")),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> sendRegistrationEmail(String email, String name) async {
    final smtpServer = gmail(
      'rowenoguin2017@gmail.com',
      'fnik dxir wamj gmjh',
    );

    final message = Message()
      ..from = Address('rowenoguin2017@gmail.com', 'Csociate App')
      ..recipients.add(email)
      ..subject = 'Registration Successful - Csociate'
      ..text =
          'Hello $name,\n\nYour registration with Csociate has been successful.\n\nThank you!';

    try {
      await send(message, smtpServer);
    } catch (e) {
      debugPrint("Email error: $e");
    }
  }

  Widget buildField(
    TextEditingController controller,
    String hint,
    bool obscure,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        decoration: InputDecoration(
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();     // ✅ ADDED
    addressController.dispose();   // ✅ ADDED
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register with Face")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            buildField(nameController, "Full Name", false),
            buildField(emailController, "Email", false),
            buildField(phoneController, "Phone Number", false),   // ✅ ADDED
            buildField(addressController, "Address", false),       // ✅ ADDED
            buildField(passwordController, "Password", true),
            buildField(confirmController, "Confirm Password", true),
            const SizedBox(height: 20),
            CameraWidget(onCapture: handleCapture),
            const SizedBox(height: 10),
            if (isFaceValid)
              const Text(
                "Face detected ✅",
                style: TextStyle(color: Colors.green),
              ),
            if (isLoading)
              const CircularProgressIndicator(),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : registerUser,
                child: const Text("Register"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}