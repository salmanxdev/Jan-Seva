// lib/repository/screens/profile/profile_form_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:janseva/repository/screens/home/home_screen.dart';
import '../../../data/india_states.dart'; // ✅ Import states & districts

const Color primaryBlue = Color(0xFF265EB9);

class ProfileFormScreen extends StatefulWidget {
  const ProfileFormScreen({super.key});

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();

  String? selectedState;
  String? selectedDistrict;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    // Autofill phone from Firebase Auth user
    final phone = FirebaseAuth.instance.currentUser?.phoneNumber;
    if (phone != null) phoneController.text = phone;

    // Load existing profile data
    _loadProfile();
  }

  /// Load existing profile from Firestore
  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc =
        await FirebaseFirestore.instance.collection("users").doc(user.uid).get();
    if (!doc.exists) return;

    final data = doc.data()!;
    setState(() {
      firstNameController.text = data["firstName"] ?? "";
      lastNameController.text = data["lastName"] ?? "";
      emailController.text = data["email"] ?? "";
      selectedState = data["state"];
      selectedDistrict = data["district"];
      pincodeController.text = data["pincode"] ?? "";
    });
  }

  /// Save user profile into Firestore + SharedPreferences
  Future<void> _saveProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No authenticated user found")),
      );
      return;
    }

    if (firstNameController.text.isEmpty ||
        lastNameController.text.isEmpty ||
        phoneController.text.isEmpty ||
        emailController.text.isEmpty ||
        selectedState == null ||
        selectedDistrict == null ||
        pincodeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final userDocRef =
          FirebaseFirestore.instance.collection("users").doc(user.uid);

      final docSnapshot = await userDocRef.get();

      // If new user → set default role
      if (!docSnapshot.exists) {
        await userDocRef.set({
          "firstName": firstNameController.text.trim(),
          "lastName": lastNameController.text.trim(),
          "phone": phoneController.text.trim(),
          "email": emailController.text.trim(),
          "state": selectedState,
          "district": selectedDistrict,
          "pincode": pincodeController.text.trim(),
          "role": "user", // ✅ default role
          "createdAt": FieldValue.serverTimestamp(),
        });
        debugPrint("✅ New user created with role: user");
      } else {
        // Existing user → update profile, but keep role if exists
        final existingData = docSnapshot.data()!;
        await userDocRef.set({
          "firstName": firstNameController.text.trim(),
          "lastName": lastNameController.text.trim(),
          "phone": phoneController.text.trim(),
          "email": emailController.text.trim(),
          "state": selectedState,
          "district": selectedDistrict,
          "pincode": pincodeController.text.trim(),
          "role": existingData["role"] ?? "user", // keep existing role or default
          "createdAt": existingData["createdAt"] ?? FieldValue.serverTimestamp(),
        });
        debugPrint("✅ Existing user profile updated");
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool("isFirstTime", false);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving profile: $e")),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundColor: primaryBlue,
                child: Icon(Icons.person, size: 60, color: Colors.white),
              ),
              const SizedBox(height: 40),
              _buildInputField("FIRST NAME", "Name", firstNameController),
              _buildInputField("LAST NAME", "Last Name", lastNameController),
              _buildInputField(
                "MOBILE NUMBER",
                "+91 0000000000",
                phoneController,
                keyboardType: TextInputType.phone,
                readOnly: true,
              ),
              _buildInputField(
                "E-MAIL",
                "example@gmail.com",
                emailController,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildDropdown(
                      "SELECT STATE",
                      indianStates,
                      selectedState,
                      (value) {
                        setState(() {
                          selectedState = value;
                          selectedDistrict = null;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildDropdown(
                      "SELECT DISTRICT",
                      selectedState != null
                          ? (indianDistricts[selectedState!] ?? [])
                          : [],
                      selectedDistrict,
                      (value) => setState(() => selectedDistrict = value),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildInputField(
                "PINCODE",
                "Enter Pincode",
                pincodeController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "COMPLETE REGISTRATION",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    "terms & conditions",
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  SizedBox(width: 8),
                  Text("|", style: TextStyle(color: Colors.black54)),
                  SizedBox(width: 8),
                  Text(
                    "privacy policy",
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(
    String label,
    String hint,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            readOnly: readOnly,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hint,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(color: primaryBlue),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: const BorderSide(color: primaryBlue, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    List<String> items,
    String? selectedValue,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: primaryBlue),
            borderRadius: BorderRadius.circular(30),
          ),
          child: DropdownButton<String>(
            value: selectedValue,
            hint: Text(label.toLowerCase()),
            isExpanded: true,
            underline: const SizedBox(),
            items: items
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}