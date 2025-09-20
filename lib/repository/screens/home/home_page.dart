import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

const primaryBlue = Color(0xFF265EB9);

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final user = FirebaseAuth.instance.currentUser;
  bool isLoading = true;

  Map<String, dynamic>? userReport;
  List<Map<String, dynamic>> areaReports = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (user == null) return;

    try {
      // 1️⃣ Fetch user profile to get pincode
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();
      final userData = userDoc.data();
      final pincode = userData?['pincode'];

      // 2️⃣ Fetch the latest report of this user
      final userReportsSnap = await FirebaseFirestore.instance
          .collection('reports')
          .where('userId', isEqualTo: user!.uid)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();
      if (userReportsSnap.docs.isNotEmpty) {
        userReport = userReportsSnap.docs.first.data();
        userReport!['reportId'] = userReportsSnap.docs.first.id;
      }

      // 3️⃣ Fetch reports in the same area
      final areaReportsSnap = await FirebaseFirestore.instance
          .collection('reports')
          .where('area', isEqualTo: pincode)
          .orderBy('createdAt', descending: true)
          .get();

      areaReports = areaReportsSnap.docs.map((doc) {
        final map = doc.data();
        map['reportId'] = doc.id;
        return map;
      }).toList();
    } catch (e) {
      debugPrint("Error loading reports: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  String _computeDays(Timestamp ts) {
    final days = DateTime.now().difference(ts.toDate()).inDays;
    return days.toString();
  }

  int _getStatusIndex(String status) {
    const statusList = [
      "Verification & Assignment",
      "Action Scheduled",
      "Work in Progress",
      "Resolved & Closed"
    ];
    return statusList.indexOf(status);
  }

  Future<String> _getThumbnail(String url) async {
    if (url.endsWith(".mp4")) {
      final thumb = await VideoThumbnail.thumbnailFile(
        video: url,
        imageFormat: ImageFormat.JPEG,
        maxHeight: 100,
        quality: 75,
      );
      return thumb ?? url;
    }
    return url;
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 App Logo (small, replacing "Jan-Seva" text)
          Center(
            child: Image.asset(
              "assets/images/logo.png",
              width: 120,
              height: 40,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 24),

          // 🔹 Complaint Status Card (User's own report)
          if (userReport != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primaryBlue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left: Status list
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Complaint Status - ${userReport!['reportId']}",
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 12),
                        ..._buildStatusItems(userReport!['status']),
                      ],
                    ),
                  ),
                  // Right: Days counter
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "Days",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _computeDays(userReport!['createdAt']),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 32),

          // 🔹 Area Reports
          const Text(
            "Recent Area Updates",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          ...areaReports.map((report) {
            return FutureBuilder<String>(
              future: _getThumbnail(report['mediaUrl']),
              builder: (context, snapshot) {
                final thumbUrl = snapshot.data ?? report['mediaUrl'];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _IssueCard(
                    imageUrl: thumbUrl,
                    issueName: report['category'],
                    area: report['area'],
                    timeTaken: _computeDays(report['createdAt']),
                    city: report['city'],
                  ),
                );
              },
            );
          }).toList(),
        ],
      ),
    );
  }

  List<Widget> _buildStatusItems(String currentStatus) {
    const statusList = [
      "Verification & Assignment",
      "Action Scheduled",
      "Work in Progress",
      "Resolved & Closed"
    ];
    final currentIndex = _getStatusIndex(currentStatus);
    return statusList
        .asMap()
        .entries
        .map(
          (entry) => _StatusItem(
            entry.value,
            isCompleted: entry.key <= currentIndex,
          ),
        )
        .toList();
  }
}

/// 🔹 Status Item Widget with colored dot/box
class _StatusItem extends StatelessWidget {
  final String text;
  final bool isCompleted;

  const _StatusItem(this.text, {this.isCompleted = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted ? Colors.green : Colors.transparent,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

/// 🔹 Issue Card Widget
class _IssueCard extends StatelessWidget {
  final String imageUrl;
  final String issueName;
  final String area;
  final String timeTaken;
  final String city;

  const _IssueCard({
    required this.imageUrl,
    required this.issueName,
    required this.area,
    required this.timeTaken,
    required this.city,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: primaryBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              bottomLeft: Radius.circular(20),
            ),
            child: Image.network(
              imageUrl,
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                "$issueName –\nArea: $area\nTime Taken: $timeTaken days\nCity: $city",
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}