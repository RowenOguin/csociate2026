import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // ✅ Server IP
  static const String baseUrl = "http://192.168.110.62/barangay_api/";

  // ================= USERS =================

  static Future<List> getUsers() async {
    try {
      final res = await http.get(Uri.parse("${baseUrl}get_users.php"));
      final data = jsonDecode(res.body);

      if (data is List) return data;
      if (data["users"] != null) return data["users"];
      if (data["data"] != null) return data["data"];

      return [];
    } catch (e) {
      debugPrint("getUsers error: $e");
      return [];
    }
  }

static Future<List> getFollowUps() async {
  final res = await http.get(
    Uri.parse("${baseUrl}get_followups.php"),
  );

  return jsonDecode(res.body);
}
static Future<bool> sendFollowUpReply(
    String userId, String followUpId, String reply) async {
  final res = await http.post(
    Uri.parse("${baseUrl}reply_followup.php"),
    body: {
      "user_id": userId,
      "followup_id": followUpId,
      "reply": reply,
    },
  );

  final data = jsonDecode(res.body);
  return data["success"] == true;
}
  static Future<bool> updateUser(
    String id,
    String name,
    String email, [
    String? password,
  ]) async {
    try {
      final body = {
        "id": id,
        "name": name,
        "email": email,
      };

      if (password != null && password.isNotEmpty) {
        body["password"] = password;
      }

      final response = await http.post(
        Uri.parse("$baseUrl/update_user.php"),
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data["success"] == true;
      }

      return false;
    } catch (e) {
      print("updateUser error: $e");
      return false;
    }
  }

  static Future<bool> deleteUser(String id) async {
    try {
      final res = await http.post(
        Uri.parse("${baseUrl}delete_user.php"),
        body: {"id": id},
      );

      final data = jsonDecode(res.body);
      return data["success"] == true;
    } catch (e) {
      debugPrint("deleteUser error: $e");
      return false;
    }
  }

  // ================= COMPLAINTS =================

  static Future<List> getComplaints() async {
    try {
      final res = await http.get(Uri.parse("${baseUrl}get_complaints.php"));
      final data = jsonDecode(res.body);
      return data is List ? data : data["complaints"] ?? [];
    } catch (e) {
      debugPrint("getComplaints error: $e");
      return [];
    }
  }

  static Future<bool> deleteComplaint(String id) async {
    final url = Uri.parse("$baseUrl/delete_complaint.php");
    final res = await http.post(url, body: {"id": id});

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data["success"] == true || data["status"] == "success";
    }
    return false;
  }

  // ================= UPDATE STATUS =================

  static Future<bool> updateStatus(String id, String status) async {
    try {
      final res = await http.post(
        Uri.parse("${baseUrl}update_status.php"),
        body: {
          "id": id,
          "status": status,
        },
      );

      final data = jsonDecode(res.body);
      return data["success"] == true;
    } catch (e) {
      debugPrint("updateStatus error: $e");
      return false;
    }
  }

  // ================= UPLOAD COMPLAINT =================

  static Future<bool> uploadComplaint(
    int userId,
    String name,
    String title,
    String description,
    File? image,
    double lat,
    double lng,
    String datetime,
  ) async {
    try {
      var request = http.MultipartRequest(
        "POST",
        Uri.parse("${baseUrl}submit_complaint.php"),
      );

      request.fields["user_id"] = userId.toString();
      request.fields["name"] = name;
      request.fields["title"] = title;
      request.fields["description"] = description;
      request.fields["latitude"] = lat.toString();
      request.fields["longitude"] = lng.toString();

      if (image != null) {
        request.files.add(
          await http.MultipartFile.fromPath("photo", image.path),
        );
      }

      final response = await request.send();
      final resBody = await response.stream.bytesToString();

      final data = jsonDecode(resBody);
      return data["status"] == "success";
    } catch (e) {
      debugPrint("UPLOAD ERROR: $e");
      return false;
    }
  }

  // ================= EMAIL =================

  static Future<void> sendWelcomeEmail(String name, String email) async {
    await http.post(
      Uri.parse("${baseUrl}send_email.php"),
      body: {
        "name": name,
        "email": email,
      },
    );
  }

  // ================= NOTIFICATIONS =================

  static Future<List> getNotifications(String userId) async {
    try {
      final res = await http.get(
        Uri.parse("${baseUrl}get_notifications.php?user_id=$userId"),
      );

      final data = jsonDecode(res.body);
      return data is List ? data : [];
    } catch (e) {
      debugPrint("getNotifications error: $e");
      return [];
    }
  }

  static Future<bool> sendNotification(
    String userId,
    String title,
    String message,
  ) async {
    try {
      final res = await http.post(
        Uri.parse("${baseUrl}send_notification.php"),
        body: {
          "user_id": userId,
          "title": title,
          "message": message,
        },
      );

      final data = jsonDecode(res.body);
      return data["status"] == "success";
    } catch (e) {
      debugPrint("sendNotification error: $e");
      return false;
    }
  }
}