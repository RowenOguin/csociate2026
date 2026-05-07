  import 'package:flutter/material.dart';
  import 'package:http/http.dart' as http;
  import 'dart:convert';

  import 'complaint_detail_screen.dart';

  class ComplaintStatusScreen extends StatefulWidget {
    final int userId;

    const ComplaintStatusScreen({super.key, required this.userId});

    @override
    State<ComplaintStatusScreen> createState() =>
        _ComplaintStatusScreenState();
  }

  class _ComplaintStatusScreenState extends State<ComplaintStatusScreen> {
    List<Map<String, dynamic>> complaints = [];
    bool isLoading = true;

    @override
    void initState() {
      super.initState();
      fetchComplaints();
    }

    Future fetchComplaints() async {
      try {
        debugPrint("USER ID: ${widget.userId}");

        var url = Uri.parse(
          "http://192.168.110.62/barangay_api/get_user_complaint.php?user_id=${widget.userId}",
        );

        var response = await http.get(url);

        debugPrint("STATUS: ${response.statusCode}");
        debugPrint("BODY: ${response.body}");

        if (response.statusCode == 200) {
          if (response.body.isEmpty) {
            setState(() {
              complaints = [];
              isLoading = false;
            });
            return;
          }

          final decoded = jsonDecode(response.body);

        List<Map<String, dynamic>> cleanList = [];

  if (decoded is List) {
    for (int i = 0; i < decoded.length; i++) {
      var item = decoded[i];

      if (item == null) {
        debugPrint("❌ NULL ITEM AT INDEX $i");
        continue;
      }

      if (item is Map) {
        try {
          cleanList.add(Map<String, dynamic>.from(item));
        } catch (e) {
          debugPrint("❌ BAD MAP AT INDEX $i: $item");
        }
      } else {
        debugPrint("❌ NOT A MAP AT INDEX $i: $item");
      }
    }
  }

          // ✅ HANDLE {"data": [...]} RESPONSE
          else if (decoded is Map && decoded["data"] is List) {
            for (var item in decoded["data"]) {
              if (item != null && item is Map) {
                try {
                  cleanList.add(Map<String, dynamic>.from(item));
                } catch (e) {
                  debugPrint("SKIPPED BAD ITEM: $item");
                }
              }
            }
          } else {
            debugPrint("UNKNOWN JSON FORMAT");
          }

          setState(() {
            complaints = cleanList.where((c) {
  final status = c["status"]?.toString().toLowerCase() ?? "";

  return status != "resolved"; // ❌ alisin resolved
}).toList();
            isLoading = false;
          });
        } else {
          debugPrint("SERVER ERROR");
          setState(() => isLoading = false);
        }
      } catch (e) {
        debugPrint("EXCEPTION: $e");
        setState(() => isLoading = false);
      }
    }

    Color getStatusColor(String? status) {
      switch (status) {
        case "Pending":
          return Colors.orange;
        case "In Progress":
          return Colors.blue;
        case "Resolved":
          return const Color.fromARGB(255, 76, 77, 76);
        case "Urgent":
          return const Color.fromARGB(255, 208, 32, 19);
        case "Dismissed":
          return Colors.grey;
        default:
          return const Color.fromARGB(255, 0, 0, 0);
      }
    }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(title: const Text("My Complaints")),

        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : complaints.isEmpty
                ? const Center(child: Text("No complaints found"))
                : ListView.builder(
                    itemCount: complaints.length,
                    itemBuilder: (context, index) {
                      final complaint = complaints[index];

                      // ✅ EXTRA SAFETY
                      if (complaint.isEmpty) {
                        return const SizedBox();
                      }

                      final title =
                          complaint["title"]?.toString() ?? "No Title";
                      final status =
                          complaint["status"]?.toString() ?? "Unknown";

                      return Card(
                        margin: const EdgeInsets.all(10),
                        child: ListTile(
                         leading: (complaint["image"] != null &&
        complaint["image"].toString().isNotEmpty)
    ?CircleAvatar(
  backgroundImage: NetworkImage(
    "http://192.168.110.62/barangay_api/uploads/${complaint['image']}",
  ),
  onBackgroundImageError: (error, stackTrace) {
    debugPrint("IMAGE ERROR: $error");
  },
)
    : CircleAvatar(
        backgroundColor: getStatusColor(status),
        child: const Icon(Icons.report, color: Colors.white),
      ),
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
  }
                        ),
                      );
                    },
                  ),
      );
    }
  }