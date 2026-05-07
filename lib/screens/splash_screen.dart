import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Spacer(),

            const Text(
              "Making Community Concerns Heard.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22,fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            const Text(
              "Simplifying citizen services for our community.",
              textAlign: TextAlign.center,
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (){
                  Navigator.pushNamed(context, "/login");
                },
                child: const Text("Get Started"),
              ),
            )
          ],
        ),
      ),
    );
  }
}