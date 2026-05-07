import 'package:flutter/material.dart';
import '../services/api.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List notifications = [];
  bool isLoading = true;

  String userId = "0";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      userId = args["userId"] ?? "0";
    }

    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    final data = await ApiService.getNotifications(userId);

    setState(() {
      notifications = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("History / Notifications")),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchNotifications,
              child: notifications.isEmpty
                  ? const Center(child: Text("No history"))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: notifications.length,
                      itemBuilder: (context, index) {
                        var n = notifications[index];

                        return Card(
                          child: ListTile(
                            leading: const Icon(Icons.notifications),
                            title: Text(n["title"] ?? "No title"),
                            subtitle: Text(n["message"] ?? ""),
                            trailing: Text(n["created_at"] ?? ""),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
