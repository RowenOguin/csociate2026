import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/api.dart';
import '../services/session.dart';

class SidebarMenu extends StatefulWidget {
  final String userName;
  final String userEmail;

  const SidebarMenu({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  @override
  State<SidebarMenu> createState() => _SidebarMenuState();
}

class _SidebarMenuState extends State<SidebarMenu> {
  String name = "";
  String email = "";
  String? image;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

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
          name = user["name"] ?? widget.userName;
          email = user["email"] ?? widget.userEmail;
          image = user["image"];
        });
      }
    } catch (e) {
      debugPrint("Sidebar error: $e");
    }
  }

  void openUserGuide() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const UserGuideScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName = name.isNotEmpty ? name : widget.userName;
    final displayEmail = email.isNotEmpty ? email : widget.userEmail;

    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 50, left: 20, bottom: 20),
            color: const Color(0xFF2F7F83),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage: (image != null && image!.isNotEmpty)
                      ? NetworkImage("${ApiService.baseUrl}uploads/$image")
                      : null,
                  child: (image == null || image!.isEmpty)
                      ? Text(
                          displayName.isNotEmpty
                              ? displayName[0].toUpperCase()
                              : "U",
                          style: const TextStyle(fontSize: 20),
                        )
                      : null,
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                    Text(
                      displayEmail,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 14),
                    ),
                  ],
                )
              ],
            ),
          ),

          const SizedBox(height: 10),

          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("Profile"),
            onTap: () async {
              await Navigator.pushNamed(context, "/profile");
              loadProfile();
            },
          ),

          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text("User Guide"),
            onTap: openUserGuide,
          ),

          const Spacer(),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout"),
            onTap: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                "/login",
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}

// ================= User Guide Screen =================
class UserGuideScreen extends StatelessWidget {
  const UserGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("User Guide"),
        backgroundColor: const Color(0xFF2F7F83),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                "A. For Residents (Mobile Application User)",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 15),
              Text(
                "Step 1: Download and Install the App",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                "- Install the CSociate mobile application (Android 12 and above).\n- Open the app once installation is complete.",
              ),
              SizedBox(height: 10),
              Text(
                "Step 2: Register an Account",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                "- Tap “Register” on the login screen.\n- Fill in the required information (name, address, contact number, etc.).\n- Complete face verification (if required by the system).\n- Submit the registration form.",
              ),
              SizedBox(height: 10),
              Text(
                "Step 3: Log In",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                "- Enter your registered username and password.\n- Tap Login to access the system.",
              ),
              SizedBox(height: 10),
              Text(
                "Step 4: Submit a Community Concern",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                "- Go to “Report Concern” section.\n- Fill out the complaint form:\n  • Type of concern\n  • Description of the issue\n  • Date and time\n  • Attach supporting files (optional, e.g., photos).\n- Submit the report.",
              ),
              SizedBox(height: 10),
              Text(
                "Step 5: Track Complaint Status",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                "- Go to “My Complaints” section.\n- View the status of submitted concerns:\n  • Pending\n  • In Progress\n  • Resolved",
              ),
              SizedBox(height: 10),
              Text(
                "Step 6: Receive Notifications",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                "- Wait for updates from the system.\n- Notifications will appear for:\n  • Status changes\n  • Responses from barangay officials",
              ),
            ],
          ),
        ),
      ),
    );
  }
}