import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/report_model.dart';
import 'storage_service.dart';
import 'package:geolocator/geolocator.dart';

class ReportService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final StorageService _storageService;

  ReportService(this._storageService);

  /// Submit a report and save JSON in Firestore
  Future<void> submitReport({
    required String category,
    required String description,
    File? photoFile,
    File? videoFile,
    File? voiceFile,
    Position? position,
    String? manualLocation,
    required String areaPincode,
    required String googleMapsApiKey,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('User not signed in');

    final userId = user.uid;
    final username = user.displayName ?? user.email ?? 'Unknown';
    final phone = user.phoneNumber;

    final reportId = 'rep${DateTime.now().millisecondsSinceEpoch}';

    String? photoUrl;
    if (photoFile != null) {
      if (position != null) {
        photoUrl = await _storageService.uploadPhotoWithMapStamp(
          photoFile: photoFile,
          latitude: position.latitude,
          longitude: position.longitude,
          reportId: reportId,
          googleMapsApiKey: googleMapsApiKey,
          userPincode: areaPincode,  // ✅ Required parameter added
        );
      } else {
        photoUrl = await _storageService.uploadFile(photoFile, 'reports/$reportId/photo.jpg');
      }
    }

    String? videoUrl;
    if (videoFile != null) {
      videoUrl = await _storageService.uploadFile(videoFile, 'reports/$reportId/video.mp4');
    }

    String? voiceUrl;
    if (voiceFile != null) {
      voiceUrl = await _storageService.uploadFile(voiceFile, 'reports/$reportId/voice.m4a');
    }

    final gpsMap = position != null
        ? {'latitude': position.latitude, 'longitude': position.longitude}
        : null;

    final report = ReportModel(
      reportId: reportId,
      userId: userId,
      username: username,
      phone: phone,
      category: category,
      description: description,
      photoUrl: photoUrl,
      videoUrl: videoUrl,
      voiceUrl: voiceUrl,
      gpsLocation: gpsMap?.map((k, v) => MapEntry(k, v.toDouble())),
      manualLocation: manualLocation,
      areaPincode: areaPincode,
      photoLocationFailed: position == null,
      createdAt: Timestamp.now(),
    );

    await _firestore.collection('reports').doc(reportId).set(report.toMap());
  }
}