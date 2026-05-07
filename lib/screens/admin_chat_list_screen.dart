import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../services/api.dart';
import 'chat_screen.dart';

class AdminChatListScreen extends StatefulWidget {
  const AdminChatListScreen({super.key});

  @override
  State<AdminChatListScreen> createState() => _AdminChatListScreenState();
}

class _AdminChatListScreenState extends State<AdminChatListScreen> {
  List users = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  // ================= FETCH USERS =================
  Future fetchUsers() async {
    try {
      final res = await http.get(
        Uri.parse("${ApiService.baseUrl}get_conversations.php"),
      );

      print("RAW RESPONSE: ${res.body}");

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);

        if (decoded is List) {
          setState(() {
            users = decoded;
            loading = false;
          });
        } else {
          print("❌ Not a List: $decoded");

          setState(() {
            users = [];
            loading = false;
          });
        }
      } else {
        print("Error fetching users: ${res.statusCode}");

        setState(() {
          loading = false;
        });
      }
    } catch (e) {
      print("Error fetching users: $e");

      setState(() {
        loading = false;
      });
    }
  }

  // ================= USER TILE =================
  Widget userTile(user) {
    final name = user['name']?.toString() ?? "No Name";
    final unread = int.tryParse(user['unread']?.toString() ?? "0") ?? 0;

   print("USER DATA: $user");

final uid = user['user_id'] ?? user['id'];

print("SELECTED UID: $uid");

    return ListTile(
      title: Text(name),

      trailing: unread > 0
          ? CircleAvatar(
              radius: 10,
              backgroundColor: Colors.red,
              child: Text(
                unread.toString(),
                style: const TextStyle(fontSize: 12, color: Colors.white),
              ),
            )
          : null,

      onTap: () {
        if (uid != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChatScreen(
  adminId: 1, // temporary admin id
  userId: int.parse(uid.toString()),
),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error: Missing user id')),
          );
        }
      },
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : users.isEmpty
              ? const Center(
                  child: Text(
                    "No conversations found",
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: fetchUsers,
                  child: ListView.builder(
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      return userTile(users[index]);
                    },
                  ),
                ),
    );
  }
}