// lib/models/report_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String reportId;
  final String userId;
  final String username;
  final String? phone;
  final String category;
  final String description;
  final String? photoUrl;
  final String? videoUrl;
  final String? voiceUrl;
  final Map<String, double>? gpsLocation;
  final String? manualLocation;
  final String areaPincode;
  final bool photoLocationFailed;
  final String status;
  final Timestamp createdAt;

  ReportModel({
    required this.reportId,
    required this.userId,
    required this.username,
    this.phone,
    required this.category,
    required this.description,
    this.photoUrl,
    this.videoUrl,
    this.voiceUrl,
    this.gpsLocation,
    this.manualLocation,
    required this.areaPincode,
    required this.photoLocationFailed,
    this.status = 'Pending',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'reportId': reportId,
      'userId': userId,
      'username': username,
      'phone': phone,
      'category': category,
      'description': description,
      'photoUrl': photoUrl,
      'videoUrl': videoUrl,
      'voiceUrl': voiceUrl,
      'gpsLocation': gpsLocation,
      'manualLocation': manualLocation,
      'areaPincode': areaPincode,
      'photoLocationFailed': photoLocationFailed,
      'status': status,
      'createdAt': createdAt,
    };
  }
}