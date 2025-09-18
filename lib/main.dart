import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'repository/screens/splash/splash_screen.dart';

void main() async {
  // Ensure Flutter widgets are initialized before using Firebase
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase
  await Firebase.initializeApp();
  // Run the app
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Jan-Seva',
      theme: ThemeData(
        // Using ColorScheme from seed ensures modern Material3 look
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        // Fallback for older widgets if needed
        primarySwatch: Colors.deepPurple,
      ),
      home: const SplashScreen(),
    );
  }
}