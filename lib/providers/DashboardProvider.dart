import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../services/api.dart';

class DashboardProvider with ChangeNotifier {
  int total = 0;
  int pending = 0;
  int resolved = 0;
  int urgent = 0;

  bool isLoading = false;

  Future<void> fetch() async {
    isLoading = true;
    notifyListeners();

    try {
      final res = await http.get(
        Uri.parse('${ApiService.baseUrl}get_dashboard_stats.php'),
      );

      final data = jsonDecode(res.body);

      total = data['total'] ?? 0;
      pending = data['pending'] ?? 0;
      resolved = data['resolved'] ?? 0;
      urgent = data['urgent'] ?? 0;
    } catch (_) {}

    isLoading = false;
    notifyListeners();
  }
}
