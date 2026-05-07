import 'package:flutter/material.dart';

import 'screens/submit_complaint_screen.dart';
import 'screens/complaint_status_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/admin_screen.dart';
import 'screens/followup_screen.dart';
import 'screens/map_screen.dart';
import 'screens/chat_screen.dart';

void main() {
  runApp(const BarangayApp());
}

class BarangayApp extends StatelessWidget {
  const BarangayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Barangay Camachiles",

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2F7F83),
        ),
        scaffoldBackgroundColor: Colors.grey[100],

        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2F7F83),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),

      initialRoute: '/',

      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
       '/chat': (context) {
  final args =
      ModalRoute.of(context)?.settings.arguments as Map? ?? {};

  return ChatScreen(
  adminId: args['admin_id'],
  userId: args['user_id'],
);
},
        // ✅ SUBMIT COMPLAINT
        '/submit': (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments as Map? ?? {};
          return SubmitComplaintScreen(
            userId: args["user_id"] ?? 0,
          );
        },

        // ✅ COMPLAINT STATUS
        '/status': (context) {
          final args =
              ModalRoute.of(context)?.settings.arguments as Map? ?? {};
          return ComplaintStatusScreen(
            userId: args["user_id"] ?? 0,
          );
        },

        '/notifications': (context) => const NotificationsScreen(),
        '/profile': (context) => ProfileScreen(),
        '/admin': (context) => const AdminScreen(),

        // ✅ FOLLOW UP (FIXED - SAFE ARGUMENTS)
        '/followup': (context) {
  final args =
      ModalRoute.of(context)?.settings.arguments as Map? ?? {};

  if (!args.containsKey('user_id')) {
    return const Scaffold(
      body: Center(
        child: Text("Error: Missing user_id"),
      ),
    );
  }

 return FollowUpScreen(
  userId: args['user_id'],
);
},

        '/map': (context) => const MapScreen(),
      },
    );
  }
}