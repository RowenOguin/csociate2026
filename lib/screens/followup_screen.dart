import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../services/api.dart';

class FollowUpScreen extends StatefulWidget {
  final int userId;

  const FollowUpScreen({super.key, required this.userId});

  @override
  State<FollowUpScreen> createState() => _FollowUpScreenState();
}

class _FollowUpScreenState extends State<FollowUpScreen> {
  final TextEditingController messageController = TextEditingController();
  bool isLoading = false;

  Future<void> sendMessage() async {
    if (messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a message")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
     final res = await http.post(
  Uri.parse("${ApiService.baseUrl}send_followup.php"),
  body: {
    "user_id": widget.userId.toString(),
    "message": messageController.text.trim(),
  },
);

      final data = jsonDecode(res.body);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["message"])),
      );

      if (data["status"] == "success") {
        messageController.clear();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Follow-up Message")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              "Send message to admin",
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: messageController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: "Type your concern or follow-up...",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : sendMessage,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Send"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}