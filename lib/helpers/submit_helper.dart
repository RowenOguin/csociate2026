import 'dart:io';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../services/api.dart';

class SubmitHelper {
  
  static Future<void> submitComplaint({
    required BuildContext context,
    required String name,
    required TextEditingController titleController,
    required TextEditingController descriptionController,
    required File? selectedImage,
    required LatLng? selectedLocation,
    required dynamic widget,
  }) async {
    try {
      if (name.isEmpty ||
          titleController.text.isEmpty ||
          descriptionController.text.isEmpty ||
          selectedLocation == null ||
          selectedImage == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please complete all fields")),
        );
        return;
      }

      final lat = selectedLocation.latitude;
      final lng = selectedLocation.longitude;

      final success = await ApiService.uploadComplaint(
  widget.userId, // 👈 ADD THIS
  name,
  titleController.text.trim(),
  descriptionController.text.trim(),
  selectedImage,
  lat,
  lng,
  DateTime.now().toIso8601String(),
);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Complaint submitted successfully")),
        );

        titleController.clear();
        descriptionController.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to submit complaint")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }
}
