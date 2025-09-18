import 'package:flutter/material.dart';
import 'package:janseva/repository/screens/otp/otp_screen.dart';

class LoginScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Center(
        child: ElevatedButton(
          child: const Text("Go to OTP Screen"),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => OtpValidationScreen()),
            );
          },
        ),
      ),
    );
  }
}