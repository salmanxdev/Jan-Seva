import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 App Title
          const Center(
            child: Text(
              "Jan-Seva",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // 🔹 Complaint Status Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF265EB9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left side: Complaint Status list
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Complaint Status - no",
                        style: TextStyle(color: Colors.white),
                      ),
                      SizedBox(height: 12),
                      _StatusItem("Verification & Assignment"),
                      _StatusItem("Action Scheduled"),
                      _StatusItem("Work in Progress"),
                      _StatusItem("Resolved & Closed"),
                    ],
                  ),
                ),
                // Right side: Days Counter
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: const [
                      Text(
                        "Days",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "00",
                        style: TextStyle(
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

          // 🔹 Recent Area Updates
          const Text(
            "recent area updates",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          _IssueCard(
            imageUrl:
                "https://via.placeholder.com/100", // replace with network or asset
            issueName: "Issue name",
            area: "Area",
            timeTaken: "Time Taken",
            city: "City",
          ),
          const SizedBox(height: 16),
          _IssueCard(
            imageUrl:
                "https://via.placeholder.com/100", // replace with network or asset
            issueName: "Issue name",
            area: "Area",
            timeTaken: "Time Taken",
            city: "City",
          ),
        ],
      ),
    );
  }
}

/// 🔹 Widget for complaint status items
class _StatusItem extends StatelessWidget {
  final String text;
  const _StatusItem(this.text);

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

/// 🔹 Widget for issue cards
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
        color: const Color(0xFF265EB9),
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
                "$issueName –\nArea: $area\nTime Taken: $timeTaken\nCity: $city",
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}