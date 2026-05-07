import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../services/api.dart';
import '../services/session.dart';

class ChatScreen extends StatefulWidget {
  final int adminId;
  final int userId;

  const ChatScreen({
    super.key,
    required this.adminId,
    required this.userId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  List messages = [];
  final TextEditingController controller = TextEditingController();
  Timer? refreshTimer;
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    fetchMessages();

    refreshTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      fetchMessages();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    refreshTimer?.cancel();
    scrollController.dispose();
    super.dispose();
  }

  // 📥 FETCH MESSAGES
  Future fetchMessages() async {
    try {
      final otherUserId =
          Session.userId == widget.adminId ? widget.userId : widget.adminId;

      final res = await http.get(Uri.parse(
          "${ApiService.baseUrl}get_messages.php?user1=${Session.userId}&user2=$otherUserId"));

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);

        if (!mounted) return;

        setState(() {
          messages = decoded is List ? decoded : [];
        });

        // auto scroll to bottom
        Future.delayed(const Duration(milliseconds: 300), () {
          if (scrollController.hasClients) {
            scrollController.jumpTo(
              scrollController.position.maxScrollExtent,
            );
          }
        });

        // ✅ mark seen
        await http.post(
          Uri.parse("${ApiService.baseUrl}mark_seen.php"),
          body: {
            "sender_id": otherUserId.toString(),
            "receiver_id": Session.userId.toString(),
          },
        );
      }
    } catch (e) {
      debugPrint("Fetch error: $e");
    }
  }

  // 📤 SEND MESSAGE
  Future sendMessage() async {
    if (controller.text.trim().isEmpty) return;

    try {
      final receiverId =
          Session.userId == widget.adminId ? widget.userId : widget.adminId;

      await http.post(
        Uri.parse("${ApiService.baseUrl}send_message.php"),
        body: {
          "sender_id": Session.userId.toString(),
          "receiver_id": receiverId.toString(),
          "message": controller.text.trim(), // ✅ IMPORTANT
        },
      );

      controller.clear();
      fetchMessages();
    } catch (e) {
      debugPrint("Send error: $e");
    }
  }

  // 💬 MESSAGE UI (Messenger Style)
Widget messageBubble(msg) {
  // ✅ DEBUG (optional)
  print("Sender: ${msg['sender_id']} | Me: ${Session.userId}");

  // ✅ LOGIC (ito ang importante)
  bool isMe =
      msg['sender_id'].toString() == Session.userId.toString();

  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 10),
    child: Row(
      mainAxisAlignment:
          isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.7,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: isMe
                ? const Color(0xFF2F7F83)
                : Colors.grey[300],
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft:
                  isMe ? const Radius.circular(20) : Radius.zero,
              bottomRight:
                  isMe ? Radius.zero : const Radius.circular(20),
            ),
          ),
          child: Text(
            msg['message'] ?? "",
            style: TextStyle(
              color: isMe ? Colors.white : Colors.black,
              fontSize: 15,
            ),
          ),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chat with Admin"),
        backgroundColor: const Color(0xFF2F7F83),
      ),
      body: Column(
        children: [
          // 📜 MESSAGE LIST
          Expanded(
            child: messages.isEmpty
                ? const Center(child: Text("No messages yet"))
                : ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.only(top: 10),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      return messageBubble(messages[index]);
                    },
                  ),
          ),

          const Divider(height: 1),

          // ✏️ INPUT AREA
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(
                      hintText: "Type message...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                IconButton(
                  icon: const Icon(Icons.send,
                      color: Color(0xFF2F7F83)),
                  onPressed: sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}