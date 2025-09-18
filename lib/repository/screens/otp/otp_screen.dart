import 'package:flutter/material.dart';
import 'package:janseva/repository/screens/profile_form/profile_form_screen.dart';

class OtpValidationScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("OTP Validation")),
      body: Center(
        child: ElevatedButton(
          child: const Text("Go to Profile Form"),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => ProfileFormScreen()),
            );
          },
        ),
      ),
    );
  }
}