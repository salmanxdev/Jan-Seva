import 'package:flutter/material.dart';

// HomeScreen (replace with your actual home screen content later)
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Home")),
      body: const Center(
        child: Text("Welcome to Home Screen!"),
      ),
    );
  }
}