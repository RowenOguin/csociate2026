import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'complaint_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  final int userId;

  const HistoryScreen({super.key, required this.userId});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> history = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchHistory();
  }

  Future fetchHistory() async {
    var url = Uri.parse(
        "http://192.168.110.62/barangay_api/get_user_complaint.php?user_id=${widget.userId}");

    var response = await http.get(url);

    final decoded = jsonDecode(response.body);

    List<Map<String, dynamic>> cleanList = [];

    if (decoded is List) {
      for (var item in decoded) {
        if (item != null && item is Map) {
          cleanList.add(Map<String, dynamic>.from(item));
        }
      }
    }

    // ✅ FILTER: ONLY RESOLVED
    history = cleanList
        .where((c) =>
            (c["status"]?.toString().toLowerCase() ?? "") == "resolved")
        .toList();

    setState(() => isLoading = false);
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "Resolved":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Complaint History")),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : history.isEmpty
              ? const Center(child: Text("No history found"))
              : ListView.builder(
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final complaint = history[index];

                    final title =
                        complaint["title"]?.toString() ?? "No Title";
                    final status =
                        complaint["status"]?.toString() ?? "Resolved";

                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(
                        title: Text(title),
                        subtitle: Text(
                          status,
                          style: TextStyle(
                            color: getStatusColor(status),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        trailing:
                            const Icon(Icons.arrow_forward_ios),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ComplaintDetailScreen(
                                complaint: complaint,
                                userId: widget.userId,
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}