import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/api.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  List followUps = [];
  List complaints = [];
  List filteredComplaints = [];
  List users = []; // 🔥 NEW (walang naaapektuhan)
  Timer? timer;

  final TextEditingController searchController = TextEditingController();

  String selectedFilter = "All";
  bool loading = true;

  int total = 0;
  int pending = 0;
  int resolved = 0;
  int urgent = 0;

  @override
  void initState() {
    super.initState();
    fetchData();

    timer = Timer.periodic(const Duration(seconds: 20), (_) {
      fetchData();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    searchController.dispose();
    super.dispose();
  }
void showReplyDialog(Map followUp) {
  final TextEditingController replyController = TextEditingController();

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Reply to Complainant"),
      content: TextField(
        controller: replyController,
        maxLines: 4,
        decoration: const InputDecoration(
          hintText: "Type your reply...",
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
            final reply = replyController.text.trim();
            print("REPLY CLICKED: $reply");
            if (reply.isEmpty) return;
print("USER ID: ${followUp['user_id']}");
  print("FOLLOWUP ID: ${followUp['id']}");
  print("REPLY: $reply");

           final success = await ApiService.sendFollowUpReply(
  followUp['user_id'].toString(),
  followUp['id'].toString(),
  reply,
);

print("SEND REPLY RESULT: $success");

            if (success) {
               await ApiService.sendNotification(
                followUp['user_id'].toString(),
                "Admin Reply",
                reply,
              );
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Reply sent successfully")),
              );

              fetchData(); // refresh
            }
          },
          child: const Text("Send"),
        ),
      ],
    ),
  );
}
  // ================= FETCH =================
  Future<void> fetchData() async {
  try {
    final f = await ApiService.getFollowUps();
    final c = await ApiService.getComplaints();
    final u = await ApiService.getUsers(); // full user objects

    int p = 0, r = 0, urgentCount = 0;
    for (var item in c) {
      final status = item['status'] ?? '';
      if (status == "Pending") p++;
      if (status == "Resolved") r++;
      if (status == "Urgent") urgentCount++;
    }

    if (!mounted) return;

    setState(() {
      // Store full user details including passwords
      followUps = f;
      users = u.map((user) {
        return {
          'id': user['id'],
          'name': user['name'],
          'email': user['email'],
          'password': user['password'], // 🔥 full password
          'face_image': user['face_image'] ?? '',
          'faceImage': user['faceImage'] ?? '',
          ...user, // include any extra keys
        };
      }).toList();

      complaints = c;
      filteredComplaints = c;
      total = c.length;
      pending = p;
      resolved = r;
      urgent = urgentCount;
      loading = false;

      // Debug print all user info
      print("===== USERS DEBUG =====");
      for (var user in users) {
        print("User: ${user['name']}");
        print("  Email: ${user['email']}");
        print("  Password: ${user['password']}");
        print("  Keys: ${user.keys.toList()}");
        print("  Full user: $user");
        print("---");
      }
      print("========================");
    });
  } catch (e) {
    debugPrint("fetch error: $e");
    setState(() => loading = false);
  }
}
  void editUserDialog(Map u) {
    final nameController = TextEditingController(text: u['name'] ?? '');
    final emailController = TextEditingController(text: u['email'] ?? '');
    final passwordController =
        TextEditingController(text: u['password'] ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit User"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: "Password"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await ApiService.updateUser(
                u['id'].toString(),
                nameController.text,
                emailController.text,
                passwordController.text,
              );

              if (success) {
                Navigator.pop(context);
                fetchData();
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
Future<void> deleteUser(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete User"),
        content: const Text("Delete this user?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await ApiService.deleteUser(id);
    fetchData();
  }
    // ================= USERS SECTION =================
  Widget userSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Users",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),

        ...users.map((u) {
          return Card(
            child: ListTile(
              title: Text(u['name'] ?? ''),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Email: ${u['email'] ?? ''}"),
                  Text("Password: ${u['password'] ?? ''}"),
                ],
              ),
              trailing: Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    TextButton.icon(
      icon: const Icon(Icons.edit, color: Colors.orange),
      label: const Text("Edit"),
      onPressed: () => editUserDialog(u),
    ),
    TextButton.icon(
      icon: const Icon(Icons.delete, color: Colors.red),
      label: const Text("Delete"),
      onPressed: () => deleteUser(u['id'].toString()),
    ),
  ],
),
            ),
          );
        }),
      ],
    );
  }
  // ================= SEARCH =================
  void search(String q) {
    setState(() {
      filteredComplaints = complaints.where((c) {
      final title = (c['title'] ?? '').toString().toLowerCase();
      final status = (c['status'] ?? '').toString().toLowerCase();

        return title.contains(q.toLowerCase()) ||
            status.contains(q.toLowerCase());
      }).toList();
    });
  }

  List get filteredByStatus {
    if (selectedFilter == "All") return filteredComplaints;

    return filteredComplaints.where((c) {
      return (c['status'] ?? '') == selectedFilter;
    }).toList();
  }

  // ================= STATUS COLOR =================
  Color statusColor(String status) {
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

  // ================= UPDATE STATUS =================
  Future<void> updateStatus(String id, String status, String? userId) async {
    final success = await ApiService.updateStatus(id, status);

    if (success && userId != null) {
      await ApiService.sendNotification(
        userId,
        "Complaint Update",
        "Your complaint #$id is now $status",
      );
    }

    fetchData();
  }

  // ================= MAP (UNCHANGED) =================
  void openDirections(double lat, double lng) async {
    final url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$lat,$lng",
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  List<Marker> get markers {
    final List<Marker> list = [];

    for (var c in filteredComplaints) {
      final lat = double.tryParse(c['latitude']?.toString() ?? '');
      final lng = double.tryParse(c['longitude']?.toString() ?? '');

      if (lat == null || lng == null) continue;

      list.add(
        Marker(
          point: LatLng(lat, lng),
          width: 40,
          height: 40,
          child: const Icon(Icons.location_pin, color: Colors.red, size: 40),
        ),
      );
    }

    return list;
  }

  Widget userFaceSection() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        "Users",
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 10),

      ...users.map((u) {
        String face = (u['face_image'] ?? '').toString().trim();

        if (face.startsWith("uploads/")) {
          face = face.replaceFirst("uploads/", "");
        }

        final hasImage = face.isNotEmpty &&
            face.toLowerCase() != "null" &&
            face.toLowerCase() != "undefined";

        final imageUrl =
            "${ApiService.baseUrl}uploads/${Uri.encodeComponent(face)}";

        return Card(
          child: ExpansionTile(
            leading: CircleAvatar(
              backgroundImage: hasImage ? NetworkImage(imageUrl) : null,
              child: !hasImage ? const Icon(Icons.person) : null,
            ),
            title: Text(u['name'] ?? 'No Name'),
            subtitle: Text(u['email'] ?? ''),

            // ================= FULL DETAILS =================
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("ID: ${u['id']}"),
                    Text("Name: ${u['name']}"),
                    Text("Email: ${u['email']}"),
                    Text("Password: ${u['password'] ?? 'N/A'}"), // ⚠️ visible admin only

                    const SizedBox(height: 10),

                    Row(
  mainAxisAlignment: MainAxisAlignment.end,
  children: [
    TextButton.icon(
      icon: const Icon(Icons.edit, color: Colors.orange),
      label: const Text("Edit"),
      onPressed: () => editUserDialog(u),
    ),

    const SizedBox(width: 8),

    ElevatedButton.icon(
      onPressed: () async {
        final success = await ApiService.updateUser(
          u['id'].toString(),
          u['name'],
          u['email'],
          u['password'] ?? '',
        );

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("User updated")),
          );
          fetchData();
        }
      },
      icon: const Icon(Icons.save),
      label: const Text("Save"),
    ),

    const SizedBox(width: 10),

    ElevatedButton.icon(
      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
      onPressed: () async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Delete User"),
            content: const Text("Are you sure you want to delete this user?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Delete"),
              ),
            ],
          ),
        );

        if (confirmed != true) return;

        await ApiService.deleteUser(u['id'].toString());
        fetchData();
      },
      icon: const Icon(Icons.delete),
      label: const Text("Delete"),
    ),
  ],
),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    ],
  );
}

  Widget buildMap() {
    return Container(
      height: 250,
      margin: const EdgeInsets.only(bottom: 10),
      child: FlutterMap(
        options: const MapOptions(
          initialCenter: LatLng(14.5995, 120.9842),
          initialZoom: 13,
        ),
        children: [
          TileLayer(
            urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
            userAgentPackageName: 'com.example.csociate',
          ),
          MarkerLayer(markers: markers),
        ],
      ),
    );
  }
// ================= DELETE COMPLAINT =================
Future<void> deleteComplaint(String id) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Delete Complaint"),
      content: const Text("Are you sure you want to delete this complaint?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text("Delete", style: TextStyle(color: Colors.red)),
        ),
      ],
    ),
  );

  if (confirmed != true) return;

  try {
    final success = await ApiService.deleteComplaint(id);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complaint deleted successfully")),
      );
      fetchData(); // refresh list
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to delete complaint")),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Error: $e")),
    );
  }
}
  // ================= STATUS DASHBOARD =================
  Widget statusDashboard() {
    Widget box(String title, int count, Color color) {
      return Expanded(
        child: Container(
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(title),
              const SizedBox(height: 5),
              Text("$count",
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(children: [
          box("Total", total, Colors.blue),
          box("Pending", pending, Colors.orange),
        ]),
        Row(children: [
          box("Resolved", resolved, Colors.green),
          box("Urgent", urgent, Colors.red),
        ]),
      ],
    );
  }

Widget followUpSection() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        "Follow-up Messages",
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 10),

      ...followUps.map((f) {
        return Card(
          child: ListTile(
            leading: const Icon(Icons.message, color: Colors.orange),
            title: Text(f['name'] ?? 'Unknown'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(f['message'] ?? ''),
                Text(
                  f['created_at'] ?? '',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),

            // ✅ ADD THIS
          trailing: const Icon(Icons.visibility, color: Colors.grey),
          ),
        );
      }),
    ],
  );
}

  // ================= FULL DETAILS =================
  void showComplaintDetails(Map c) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        // 🔧 SAFE PHOTO CLEANING
        String photo = (c['photo'] ?? '').toString().trim();

        // remove uploads/ prefix kung meron
        if (photo.startsWith("uploads/")) {
          photo = photo.replaceFirst("uploads/", "");
        }

        // extra safety
        final hasImage = photo.isNotEmpty && photo.toLowerCase() != "null";

        if (photo.startsWith("uploads/")) {
          photo = photo.replaceFirst("uploads/", "");
        }

        final imageUrl =
            "${ApiService.baseUrl}uploads/${Uri.encodeComponent(photo)}";
        print("PHOTO VALUE: $photo");
        print("HAS IMAGE: $hasImage");
        print("IMAGE URL: $imageUrl");
        return Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c['title'] ?? '',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text("Status: ${c['status'] ?? ''}"),
                Text("Description: ${c['description'] ?? ''}"),
                const SizedBox(height: 10),

                // ✅ IMAGE FIXED
                hasImage
                    ? Image.network(
                        imageUrl,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Text("❌ Failed to load:\n$imageUrl");
                        },
                      )
                    : const Text(
                        "No image uploaded",
                        style: TextStyle(color: Colors.grey),
                      ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ================= CARD (YOUR BUTTONS UNCHANGED) =================
  Widget card(Map c) {
    final status = c['status'] ?? '';

    final lat = double.tryParse(c['latitude']?.toString() ?? '');
    final lng = double.tryParse(c['longitude']?.toString() ?? '');

    final userId = c['user_id']?.toString() ?? '';

    Map? user;
    try {
      user = users.firstWhere(
        (u) => u['id']?.toString() == userId,
      );
    } catch (_) {
      user = null;
    }

    String face = (user?['face_image'] ?? '').toString().trim();

    if (face.startsWith("uploads/")) {
      face = face.replaceFirst("uploads/", "");
    }

    final hasImage = face.isNotEmpty &&
        face.toLowerCase() != "null" &&
        face.toLowerCase() != "undefined";

    final imageUrl =
        "${ApiService.baseUrl}uploads/${Uri.encodeComponent(face)}";

    final userName = (user?['name'] ?? c['name'] ?? 'Unknown User').toString();

    final rawDate =
        (c['created_at'] ?? c['date_created'] ?? c['date'] ?? '').toString();

    String complaintDate = '';

    if (rawDate.isNotEmpty) {
      try {
        final dt = DateTime.parse(rawDate).toLocal();

        complaintDate =
            "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} "
            "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
      } catch (_) {
        complaintDate = rawDate;
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: statusColor(status).withOpacity(0.15),
              backgroundImage: hasImage ? NetworkImage(imageUrl) : null,
              child: !hasImage
                  ? Icon(
                      Icons.person,
                      color: statusColor(status),
                    )
                  : null,
            ),
            title: Text(
              c['title'] ?? "",
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(userName),
                Text(status),
                if (complaintDate.isNotEmpty)
                  Text(
                    "Complained: $complaintDate",
                    style: const TextStyle(fontSize: 12),
                  ),
              ],
            ),
            onTap: () => showComplaintDetails(c),
          ),
 Row(
  mainAxisAlignment: MainAxisAlignment.end,
  children: [
    IconButton(
      icon: const Icon(Icons.verified, color: Colors.blue),
      onPressed: () {
        if (lat != null && lng != null) {
          openDirections(lat, lng);
        }

        updateStatus(
          c['id']?.toString() ?? '',
          "In Progress",
          c['user_id']?.toString(),
        );
      },
    ),

    IconButton(
      icon: const Icon(Icons.reply, color: Colors.green),
      onPressed: () async {
        await ApiService.sendNotification(
          c['user_id']?.toString() ?? '',
          "Complaint Response",
          "Your complaint has been responded by admin.",
        );

        await updateStatus(
          c['id']?.toString() ?? '',
          "Resolved",
          c['user_id']?.toString(),
        );
      },
    ),

    IconButton(
      icon: const Icon(Icons.delete, color: Colors.black),
      onPressed: () => deleteComplaint(c['id']?.toString() ?? ''),
    ),
  ],
),
          const SizedBox(height: 5),
          Wrap(
            spacing: 5,
            children: [
              ElevatedButton(
                onPressed: () =>
                    updateStatus(c['id'].toString(), "Pending", c['user_id']),
                child: const Text("Pending"),
              ),
              ElevatedButton(
                onPressed: () => updateStatus(
                    c['id'].toString(), "In Progress", c['user_id']),
                child: const Text("In Progress"),
              ),
              ElevatedButton(
                onPressed: () =>
                    updateStatus(c['id'].toString(), "Resolved", c['user_id']),
                child: const Text("Resolved"),
              ),
              ElevatedButton(
                onPressed: () =>
                    updateStatus(c['id'].toString(), "Urgent", c['user_id']),
                child: const Text("Urgent"),
              ),
              ElevatedButton(
                onPressed: () =>
                    updateStatus(c['id'].toString(), "Dismissed", c['user_id']),
                child: const Text("Dismiss"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ================= BUILD =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
    appBar: AppBar(
  title: const Text("Admin Dashboard"),
  backgroundColor: const Color(0xFF2F7F83),
),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                followUpSection(),
const SizedBox(height: 20),
                  buildMap(),
                  userFaceSection(),
                  const SizedBox(height: 10),
                  statusDashboard(),
                  const SizedBox(height: 10),
                  TextField(
                    controller: searchController,
                    onChanged: search,
                    decoration: const InputDecoration(
                      hintText: "Search complaints...",
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...filteredByStatus.map((c) => card(c)),
                ],
              ),
            ),
    );
  }
}
