import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:janseva/repository/screens/home/home_screen.dart';

class ProfileFormScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile Form")),
      body: Center(
        child: ElevatedButton(
          child: const Text("Submit & Go to Home"),
          onPressed: () async {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setBool("isFirstTime", false);

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
            );
          },
        ),
      ),
    );
  }
}