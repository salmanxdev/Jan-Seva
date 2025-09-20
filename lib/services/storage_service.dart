// lib/services/storage_service.dart
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload a file to Firebase Storage with metadata
  Future<String> uploadFile(
    File file,
    String destinationPath, {
    Map<String, String>? customMetadata,
  }) async {
    final ref = _storage.ref().child(destinationPath);

    final metadata = SettableMetadata(customMetadata: customMetadata);

    final snapshot = await ref.putFile(file, metadata);
    return await snapshot.ref.getDownloadURL();
  }

  /// Stamp a Google Static Map on the photo and upload the stamped file
  Future<String> uploadPhotoWithMapStamp({
    required File photoFile,
    required double latitude,
    required double longitude,
    required String reportId,
    required String userPincode, // uploader's area
    required String googleMapsApiKey,
  }) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    // 1️⃣ Fetch static map image
    final mapUrl =
        'https://maps.googleapis.com/maps/api/staticmap?center=$latitude,$longitude&zoom=16&size=600x200&markers=color:red%7C$latitude,$longitude&key=$googleMapsApiKey';

    final response = await http.get(Uri.parse(mapUrl));
    if (response.statusCode != 200) {
      // fallback: upload original photo with metadata
      return uploadFile(
        photoFile,
        'reports/$reportId/photo.jpg',
        customMetadata: {'uploaderUid': uid, 'pincode': userPincode},
      );
    }

    final mapImg = img.decodeImage(response.bodyBytes);
    if (mapImg == null) {
      return uploadFile(
        photoFile,
        'reports/$reportId/photo.jpg',
        customMetadata: {'uploaderUid': uid, 'pincode': userPincode},
      );
    }

    // 2️⃣ Load main photo
    final photoBytes = await photoFile.readAsBytes();
    final photoImg = img.decodeImage(photoBytes);
    if (photoImg == null) {
      return uploadFile(
        photoFile,
        'reports/$reportId/photo.jpg',
        customMetadata: {'uploaderUid': uid, 'pincode': userPincode},
      );
    }

    // Resize map to ~30% width of photo
    final mapWidth = (photoImg.width * 0.35).toInt();
    final resizedMap = img.copyResize(mapImg, width: mapWidth);

    // Position bottom-right
    final margin = 10;
    final dstX = photoImg.width - resizedMap.width - margin;
    final dstY = photoImg.height - resizedMap.height - margin;

    // 3️⃣ Draw thin red border rectangle around the map area
    final borderColor = img.getColor(255, 0, 0); // Red
    // Top line
    img.drawLine(photoImg, dstX - 6, dstY - 6, dstX + resizedMap.width + 6, dstY - 6, borderColor);
    // Bottom line
    img.drawLine(photoImg, dstX - 6, dstY + resizedMap.height + 6, dstX + resizedMap.width + 6,
        dstY + resizedMap.height + 6, borderColor);
    // Left line
    img.drawLine(photoImg, dstX - 6, dstY - 6, dstX - 6, dstY + resizedMap.height + 6, borderColor);
    // Right line
    img.drawLine(photoImg, dstX + resizedMap.width + 6, dstY - 6,
        dstX + resizedMap.width + 6, dstY + resizedMap.height + 6, borderColor);

    // 4️⃣ Overlay map on top of photo
    img.copyInto(photoImg, resizedMap, dstX: dstX, dstY: dstY, blend: true);

    // 5️⃣ Encode new stamped image
    final stampedBytes = img.encodeJpg(photoImg, quality: 85);
    final tmpDir = await getTemporaryDirectory();
    final stampedFile = File(
      '${tmpDir.path}/stamped_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await stampedFile.writeAsBytes(stampedBytes);

    // 6️⃣ Upload to Firebase Storage with metadata
    final uploadedUrl = await uploadFile(
      stampedFile,
      'reports/$reportId/photo.jpg',
      customMetadata: {'uploaderUid': uid, 'pincode': userPincode},
    );

    // Cleanup temporary file
    try {
      if (await stampedFile.exists()) await stampedFile.delete();
    } catch (_) {}

    return uploadedUrl;
  }
}