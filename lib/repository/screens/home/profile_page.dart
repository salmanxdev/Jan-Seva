import 'package:flutter/material.dart';

const primaryBlue = Color(0xFF265EB9);

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 🔹 Profile Picture
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 55,
                      backgroundColor: primaryBlue,
                      child: const CircleAvatar(
                        radius: 52,
                        backgroundImage: AssetImage("assets/images/profile.png"), 
                        // replace with NetworkImage if loading from internet
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "FIRST NAME",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // 🔹 First Name
              _buildTextField("FIRST NAME", "Name"),

              const SizedBox(height: 20),

              // 🔹 Last Name
              _buildTextField("LAST NAME", "Last Name"),

              const SizedBox(height: 20),

              // 🔹 Mobile Number
              _buildTextField("MOBILE NUMBER", "+91 0000000000"),

              const SizedBox(height: 20),

              // 🔹 Email
              _buildTextField("E-MAIL", "example@gmail.com"),
            ],
          ),
        ),
      ),
    );
  }

  // 🔹 Custom Text Field Builder
  Widget _buildTextField(String label, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.grey),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: primaryBlue, width: 1.5),
              borderRadius: BorderRadius.circular(30),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: primaryBlue, width: 2),
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
      ],
    );
  }
}