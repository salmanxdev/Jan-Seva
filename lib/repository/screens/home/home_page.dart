// lib/screens/home/home_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';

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
  List<String> debugLogs = [];
  final Map<String, String> _thumbnailCache = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void addLog(String message) {
    debugLogs.add(message);
  }

  Future<void> _loadData() async {
    if (user == null) {
      addLog("❌ No user logged in");
      setState(() => isLoading = false);
      return;
    }

    setState(() {
      isLoading = true;
      debugLogs.clear();
    });

    try {
      // 🔹 1️⃣ Get user profile pincode
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();

      final userData = userDoc.data() ?? {};
      final rawPincode = userData['areaPincode'] ?? userData['pincode'];
      final pincode = rawPincode?.toString().trim();

      addLog("✅ User data: $userData");
      addLog("ℹ️ User pincode: $pincode");

      // 🔹 2️⃣ Latest user report
      final userReportsSnap = await FirebaseFirestore.instance
          .collection('reports')
          .where('userId', isEqualTo: user!.uid)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      if (userReportsSnap.docs.isNotEmpty) {
        userReport = userReportsSnap.docs.first.data();
        userReport!['reportId'] = userReportsSnap.docs.first.id;
        addLog("✅ Found user report: ${userReport!['reportId']}");
        if (!userReport!.containsKey('createdAt')) {
          addLog("⚠️ Missing createdAt in user report");
        }
      } else {
        userReport = null;
        addLog("⚠️ No report found for this user");
      }

      // 🔹 3️⃣ Reports in same area
      if (pincode != null && pincode.isNotEmpty) {
        final areaReportsSnap = await FirebaseFirestore.instance
            .collection('reports')
            .where('areaPincode', isEqualTo: pincode)
            .orderBy('createdAt', descending: true)
            .get();

        areaReports = areaReportsSnap.docs.map((doc) {
          final map = doc.data();
          map['reportId'] = doc.id;

          // Highlight missing fields
          if (!map.containsKey('createdAt')) addLog("⚠️ Missing createdAt in ${doc.id}");
          if (!map.containsKey('areaPincode')) addLog("⚠️ Missing areaPincode in ${doc.id}");
          return map;
        }).toList();

        addLog("✅ Found ${areaReports.length} area reports");
      } else {
        addLog("⚠️ User profile has no pincode");
        areaReports = [];
      }
    } catch (e) {
      addLog("❌ Error loading reports: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  String _computeDays(Timestamp ts) =>
      DateTime.now().difference(ts.toDate()).inDays.toString();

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
    if (_thumbnailCache.containsKey(url)) return _thumbnailCache[url]!;

    if (url.endsWith(".mp4")) {
      try {
        final tempDir = await getTemporaryDirectory();
        final thumbPath = await VideoThumbnail.thumbnailFile(
          video: url,
          thumbnailPath: tempDir.path,
          imageFormat: ImageFormat.JPEG,
          maxHeight: 120,
          quality: 75,
        );
        if (thumbPath != null) {
          _thumbnailCache[url] = thumbPath;
          return thumbPath;
        }
      } catch (_) {}
    }
    _thumbnailCache[url] = url;
    return url;
  }

  Future<void> _refresh() async => _loadData();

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
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Center(
                  child: Image.asset(
                    "assets/images/logo.png",
                    width: 120,
                    height: 40,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 18),

                // 🔹 User Complaint Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: primaryBlue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Complaint Status - ${userReport?['reportId'] ?? 'No report yet'}",
                              style: const TextStyle(color: Colors.white),
                            ),
                            const SizedBox(height: 12),
                            if (userReport != null)
                              ..._buildStatusItems(userReport!['status'])
                            else
                              const Text(
                                "You have not reported any issue yet.",
                                style: TextStyle(color: Colors.white70),
                              ),
                          ],
                        ),
                      ),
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
                              userReport != null
                                  ? _computeDays(userReport!['createdAt'])
                                  : "0",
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

                // 🔹 Area Reports Section
                const Text(
                  "Recent Area Updates",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                if (areaReports.isEmpty)
                  const Text("No recent updates",
                      style: TextStyle(color: Colors.black54))
                else
                  ...areaReports.map((report) {
                    final mediaUrl =
                        report['photoUrl'] ?? report['videoUrl'] ?? '';
                    return FutureBuilder<String>(
                      future: _getThumbnail(mediaUrl),
                      builder: (context, snapshot) {
                        final thumbUrl = snapshot.data ?? mediaUrl;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _IssueCard(
                            imageUrl: thumbUrl,
                            issueName: report['category'] ?? 'Issue',
                            area: report['areaPincode'] ?? 'Unknown',
                            timeTaken: report.containsKey('createdAt')
                                ? _computeDays(report['createdAt'])
                                : "N/A",
                            city: report['district'] ??
                                report['town'] ??
                                report['city'] ??
                                '',
                          ),
                        );
                      },
                    );
                  }).toList(),

                const SizedBox(height: 24),
                // 🔹 Debug Logs Panel
                ExpansionTile(
                  title: const Text(
                    "Debug Logs",
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  children: debugLogs
                      .map((e) => Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Text(
                              e,
                              style: const TextStyle(
                                  fontSize: 13, color: Colors.black87),
                            ),
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
        ),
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
    Widget imageWidget;
    if (imageUrl.startsWith('http')) {
      imageWidget = Image.network(
        imageUrl,
        width: 100,
        height: 100,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _errorBox(),
      );
    } else {
      imageWidget = Image.file(
        File(imageUrl),
        width: 100,
        height: 100,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _errorBox(),
      );
    }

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
            child: imageWidget,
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

  Widget _errorBox() => Container(
        width: 100,
        height: 100,
        color: Colors.grey,
        child: const Icon(Icons.image, color: Colors.white),
      );
}