import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../services/api.dart';

class SubmitComplaintScreen extends StatefulWidget {
 const SubmitComplaintScreen({super.key, required this.userId});

  final int userId;

  @override
  State<SubmitComplaintScreen> createState() => _SubmitComplaintScreenState();
}

class _SubmitComplaintScreenState extends State<SubmitComplaintScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  File? image;
  final picker = ImagePicker();

  String name = "";
  bool isLoading = false;

  LatLng? selectedLocation;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      name = args["name"] ?? "";
    }
    
  }

  // 📷 IMAGE PICKER
  Future<void> pickImage() async {
    final picked = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    if (picked != null) {
      setState(() {
        image = File(picked.path);
      });
    }
  }

  // 🗺️ MAP PICKER (SAFE)
  Future<void> pickFromMap() async {
    final result = await Navigator.pushNamed(context, '/map');

    if (result is LatLng) {
      setState(() {
        selectedLocation = result;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No location selected from map")),
      );
    }
  }

  // 💾 SUBMIT (100% SAFE FIX)
  Future<void> submit() async {
    if (titleController.text.isEmpty ||
        descriptionController.text.isEmpty ||
        selectedLocation == null ||
        image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete all fields")),
      );
      return;
    }

    setState(() => isLoading = true);
    final loc = selectedLocation!;
    final lat = loc.latitude;
    final lng = loc.longitude;
    final now = DateTime.now().toIso8601String();

    final ok = await ApiService.uploadComplaint(
      widget.userId,
      name,
      titleController.text.trim(),
      descriptionController.text.trim(),
      image,
      lat,
      lng,
      now, // 🔥 ADD TIME HERE
    );

    setState(() => isLoading = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complaint submitted successfully")),
      );

      titleController.clear();
      descriptionController.clear();

      setState(() {
        image = null;
        selectedLocation = null;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to submit complaint")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text("Submit Complaint"),
        backgroundColor: const Color(0xFF2F7F83),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 👤 USER
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0xFF2F7F83),
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Text(name.isEmpty ? "User" : name),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 📝 FORM
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: "Title",
                      prefixIcon: Icon(Icons.title),
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: descriptionController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: "Description",
                      prefixIcon: Icon(Icons.description),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // 📍 MAP BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.map),
                      label: Text(
                        selectedLocation == null
                            ? "Pick Location from Map"
                            : "Location Selected ✔",
                      ),
                      onPressed: pickFromMap,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // 📷 IMAGE
                  if (image != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(image!, height: 150),
                    ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: pickImage,
                      icon: const Icon(Icons.image),
                      label: const Text("Take Photo"),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // 💾 SUBMIT
                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2F7F83),
                        padding: const EdgeInsets.all(14),
                      ),
                      onPressed: isLoading ? null : submit,
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Submit Complaint"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
