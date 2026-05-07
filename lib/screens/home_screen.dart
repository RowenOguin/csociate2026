import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../widgets/sidebar_menu.dart';
import '../services/api.dart';
import '../screens/services/session.dart';
import '../screens/history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}
class UserGuideScreen extends StatelessWidget {
  const UserGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("User Guide"),
        backgroundColor: const Color(0xFF2F7F83),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [

            Text(
              "A. For Residents (Mobile Application User)",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 15),

            Text(
              "Step 1: Download and Install the App\n"
              "- Install the CSociate mobile application (Android 12 and above).\n"
              "- Open the app once installation is complete.\n",
            ),

            SizedBox(height: 10),

            Text(
              "Step 2: Register an Account\n"
              "- Tap 'Register' on the login screen.\n"
              "- Fill in required information (name, address, contact number, etc.).\n"
              "- Complete face verification (if required).\n"
              "- Submit registration form.\n",
            ),

            SizedBox(height: 10),

            Text(
              "Step 3: Log In\n"
              "- Enter your registered username and password.\n"
              "- Tap Login to access the system.\n",
            ),

            SizedBox(height: 10),

            Text(
              "Step 4: Submit a Community Concern\n"
              "- Go to 'Report Concern' section.\n"
              "- Fill out complaint form:\n"
              "  • Type of concern\n"
              "  • Description\n"
              "  • Date & time\n"
              "  • Attach photo (optional)\n"
              "- Submit report.\n",
            ),

            SizedBox(height: 10),

            Text(
              "Step 5: Track Complaint Status\n"
              "- Go to 'My Complaints'\n"
              "- View status:\n"
              "  • Pending\n"
              "  • In Progress\n"
              "  • Resolved\n",
            ),

            SizedBox(height: 10),

            Text(
              "Step 6: Receive Notifications\n"
              "- You will receive updates for:\n"
              "  • Status changes\n"
              "  • Admin responses\n"
              "  • System updates\n",
            ),

            SizedBox(height: 20),

            Text(
              "Need Help?\n"
              "- You may send a follow-up message to the admin through the app.",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
class _HomeScreenState extends State<HomeScreen> {
  int total = 0;
  int pending = 0;
  int resolved = 0;
  int urgent = 0;

  bool isLoading = true;
  Timer? liveTimer;

  Map<String, dynamic> user = {};
void showFollowUpDialog(BuildContext context, int userId) {
    final TextEditingController msgController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Follow Up to Admin"),
        content: TextField(
          controller: msgController,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: "Type your message (e.g. follow up on my complaint...)",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final message = msgController.text.trim();

              if (message.isEmpty) return;

              final res = await http.post(
                Uri.parse("${ApiService.baseUrl}send_followup.php"),
                body: {
                  "user_id": userId.toString(),
                  "message": message,
                },
              );

              final data = jsonDecode(res.body);

              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    data["success"] == true
                        ? "Follow-up sent to admin successfully"
                        : "Failed to send follow-up",
                  ),
                ),
              );
            },
            child: const Text("Send"),
          ),
        ],
      ),
    );
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      user = args;
    }
  }

  @override
  void initState() {
    super.initState();
    fetchStats();

    liveTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) fetchStats();
    });
  }

  @override
  void dispose() {
    liveTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchStats() async {
    try {
      final res = await http.get(
        Uri.parse('${ApiService.baseUrl}get_dashboard_stats.php'),
      );

      final data = jsonDecode(res.body);

      if (!mounted) return;

      setState(() {
        total = data['total'] ?? 0;
        pending = data['pending'] ?? 0;
        resolved = data['resolved'] ?? 0;
        urgent = data['urgent'] ?? 0;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  Future<void> logout() async {
    await Session.clear();
    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final name = user['name'] ?? "Resident";
    final email = user['email'] ?? "";
    final int userId = user['user_id'] ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      // ✅ FIXED HERE
      drawer: SidebarMenu(
        userName: name,
        userEmail: email,
      ),

      appBar: AppBar(
        backgroundColor: const Color(0xFF2F7F83),
        title: const Text("Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          )
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: fetchStats,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [

              Container(
  margin: const EdgeInsets.only(bottom: 10),
  width: double.infinity,
  child: ElevatedButton(
    style: ElevatedButton.styleFrom(
      padding: const EdgeInsets.symmetric(vertical: 14),
      backgroundColor: Colors.orange,
    ),
    onPressed: () {
      showFollowUpDialog(context, userId);
    },
    child: const Text("Follow Up to Admin"),
  ),
),
              // ================= HEADER =================
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(0xFF2F7F83),
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Welcome, $name",
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(email, style: const TextStyle(color: Colors.grey)),
                      ],
                    )
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ================= STATS =================
              isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : GridView(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.3,
                      ),
                      children: [
                        statCard("Total", total, Colors.blue),
                        statCard("Pending", pending, Colors.orange),
                        statCard("Resolved", resolved, Colors.green),
                        statCard("Urgent", urgent, Colors.red),
                      ],
                    ),

              const SizedBox(height: 25),

              const Text(
                "Quick Actions",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              actionButton(
                context,
                "Open Map",
                "/map",
                {},
              ),

              actionButton(
                context,
                "Submit Complaint",
                "/submit",
                {"name": name, "user_id": userId},
              ),

              actionButton(
                context,
                "Track Status",
                "/status",
                {"user_id": userId},
              ),
           Container(
  margin: const EdgeInsets.only(bottom: 10),
  width: double.infinity,
  child: ElevatedButton(
    style: ElevatedButton.styleFrom(
      padding: const EdgeInsets.symmetric(vertical: 14),
      backgroundColor: const Color(0xFF2F7F83),
    ),
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const UserGuideScreen(),
        ),
      );
    },
    child: const Text("User Guide"),
  ),
),

              Container(
                margin: const EdgeInsets.only(bottom: 10),
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: const Color(0xFF2F7F83),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HistoryScreen(userId: userId),
                      ),
                    );
                  },
                  child: const Text("History"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget statCard(String title, int value, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title),
            Text(
              "$value",
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget actionButton(
      BuildContext context, String text, dynamic route, Map args) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          backgroundColor: const Color(0xFF2F7F83),
        ),
        onPressed: () {
          if (route is String) {
            Navigator.pushNamed(context, route, arguments: args);
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => route),
            );
          }
        },
        child: Text(text),
      ),
    );
  }
}