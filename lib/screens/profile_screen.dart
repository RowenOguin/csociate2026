import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

import '../services/api.dart';
import '../services/session.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _image;
  String? serverImage;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  final picker = ImagePicker();

  bool isLoading = true; // for loadProfile
bool isSaving = false; // for saveProfile // for saveProfile

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });
    }
  }

  // ================= LOAD PROFILE =================
  Future<void> loadProfile() async {
  try {
    final res = await http.get(
      Uri.parse(
        "${ApiService.baseUrl}get_profile.php?user_id=${Session.userId}",
      ),
    );

    final data = jsonDecode(res.body);

    if (data["success"] == true || data["status"] == "success") {
      final user = data["data"];

      setState(() {
        nameController.text = user["name"] ?? "";
        emailController.text = user["email"] ?? "";
        phoneController.text = user["phone"] ?? "";
        addressController.text = user["address"] ?? "";
        serverImage = user["image"];
      });
    }
  } catch (e) {
    debugPrint("PROFILE ERROR: $e");
  } finally {
    if (mounted) {
      setState(() => isLoading = false);
    }
  }
}
  // ================= SAVE PROFILE =================
  Future<void> saveProfile() async {
  setState(() => isSaving = true); // ✅ Start loading

  try {
    final request = http.MultipartRequest(
      "POST",
      Uri.parse("${ApiService.baseUrl}update_profile.php"),
    );

   if (Session.userId == null) {
  setState(() => isSaving = false);
  debugPrint("USER ID IS NULL");
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("User not logged in")),
  );
  return;
}

request.fields["user_id"] = Session.userId.toString();
    request.fields["name"] = nameController.text.trim();
    request.fields["email"] = emailController.text.trim();
    request.fields["phone"] = phoneController.text.trim();
    request.fields["address"] = addressController.text.trim();

    if (_image != null) {
      request.files.add(
        await http.MultipartFile.fromPath("image", _image!.path),
      );
    }

    final response = await request.send();
    final res = await response.stream.bytesToString();
    final data = jsonDecode(res);

    if (data["success"] == true || data["status"] == "success") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile Updated")),
      );

      loadProfile(); // refresh UI
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["message"] ?? "Update Failed")),
      );
    }
  } catch (e) {
    debugPrint("SAVE ERROR: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error: $e")),
    );
  } finally {
    if (mounted) setState(() => isSaving = false); // ✅ Stop loading
  }
}

  // ================= IMAGE =================
 ImageProvider profileImage() {
  if (_image != null) return FileImage(_image!);

  if (serverImage != null && serverImage!.isNotEmpty) {
    final url =
        "${ApiService.baseUrl}uploads/${serverImage!.trim()}";

    debugPrint("PROFILE IMAGE URL: $url");

    return NetworkImage(url);
  }

  return const AssetImage("assets/avatar.png");
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: pickImage,
                    child: CircleAvatar(
                      radius: 55,
                      backgroundImage: profileImage(),
                      child: (_image == null && serverImage == null)
                          ? const Icon(Icons.camera_alt)
                          : null,
                    ),
                  ),

                  const SizedBox(height: 20),

                  field("Full Name", nameController),
                  const SizedBox(height: 10),
                  field("Email", emailController),
                  const SizedBox(height: 10),
                  field("Phone", phoneController),
                  const SizedBox(height: 10),
                  field("Address", addressController),

                  const SizedBox(height: 25),

SizedBox(
  width: double.infinity,
  child: ElevatedButton(
    onPressed: isSaving ? null : saveProfile,
    child: isSaving
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          )
        : const Text("Save Profile"),
  ),
),
                ],
              ),
            ),
    );
  }

  Widget field(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}