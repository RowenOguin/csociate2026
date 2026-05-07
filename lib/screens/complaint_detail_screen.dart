import 'package:flutter/material.dart';

class ComplaintDetailScreen extends StatelessWidget {
  final Map<String, dynamic>? complaint;
  final int userId;

  const ComplaintDetailScreen({
    super.key,
    required this.complaint,
    required this.userId,
  });

  Color getStatusColor(String status) {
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
    // ✅ SAFE DATA
    final data = complaint ?? {};

    final title = data["title"]?.toString() ?? "No Title";
    final description =
        data["description"]?.toString() ?? "No Description";
    final status = data["status"]?.toString() ?? "Unknown";
    final date = data["created_at"]?.toString() ?? "N/A";
    final photo = data["photo"]?.toString() ?? "";

    return Scaffold(
      appBar: AppBar(title: const Text("Complaint Details")),

      // ✅ SCROLLABLE (important)
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ TITLE
            Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            // ✅ STATUS
            Row(
              children: [
                const Text("Status: "),
                Text(
                  status,
                  style: TextStyle(
                    color: getStatusColor(status),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ✅ IMAGE (NEW)
            if (photo.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  "http://192.168.110.62/barangay_api/uploads/$photo",
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,

                  // loading
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const Center(
                        child: CircularProgressIndicator());
                  },

                  // error
                  errorBuilder: (context, error, stackTrace) {
                    return const Text("Failed to load image");
                  },
                ),
              ),

            const SizedBox(height: 20),

            // ✅ DESCRIPTION
            const Text(
              "Description",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(description),

            const SizedBox(height: 20),

            // ✅ DATE
            const Text(
              "Date Submitted",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            Text(date),
          ],
        ),
      ),
    );
  }
}