// lib/screens/profile/profile_page.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const primaryBlue = Color(0xFF265EB9);

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final user = FirebaseAuth.instance.currentUser;
  Map<String, dynamic>? userData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user!.uid)
            .get();
        if (doc.exists) {
          setState(() {
            userData = doc.data();
            isLoading = false;
          });
        } else {
          setState(() => isLoading = false);
        }
      } catch (e) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error fetching profile: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 🔹 User Avatar Icon
              const CircleAvatar(
                radius: 50,
                backgroundColor: primaryBlue,
                child: Icon(Icons.person, size: 60, color: Colors.white),
              ),
              const SizedBox(height: 40),
              Text(
                "${userData?['firstName'] ?? ''} ${userData?['lastName'] ?? ''}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 40),

              // 🔹 Fields
              _buildTextField("FIRST NAME", userData?['firstName'] ?? ''),
              const SizedBox(height: 20),
              _buildTextField("LAST NAME", userData?['lastName'] ?? ''),
              const SizedBox(height: 20),
              _buildTextField("MOBILE NUMBER", userData?['phone'] ?? ''),
              const SizedBox(height: 20),
              _buildTextField("E-MAIL", userData?['email'] ?? ''),
              const SizedBox(height: 20),
              _buildTextField("STATE", userData?['state'] ?? ''),
              const SizedBox(height: 20),
              _buildTextField("DISTRICT", userData?['district'] ?? ''), // ✅ Fixed key
              const SizedBox(height: 20),
              _buildTextField("PINCODE", userData?['pincode'] ?? ''), // ✅ Added pincode
            ],
          ),
        ),
      ),
    );
  }

  // 🔹 Helper: Read-only Text Field
  Widget _buildTextField(String label, String value) {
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
          readOnly: true,
          decoration: InputDecoration(
            hintText: value,
            hintStyle: const TextStyle(color: Colors.black54),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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