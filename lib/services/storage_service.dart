// lib/services/storage_service.dart
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadFile(File file, String destinationPath) async {
    final ref = _storage.ref().child(destinationPath);
    final uploadTask = ref.putFile(file);
    final snapshot = await uploadTask;
    final url = await snapshot.ref.getDownloadURL();
    return url;
  }

  /// Stamp a Google Static Map on the photo and upload the stamped file.
  Future<String> uploadPhotoWithMapStamp({
    required File photoFile,
    required double latitude,
    required double longitude,
    required String reportId,
    required String googleMapsApiKey,
  }) async {
    // 1: fetch static map
    final mapUrl =
        'https://maps.googleapis.com/maps/api/staticmap?center=$latitude,$longitude&zoom=16&size=600x200&markers=color:red%7C$latitude,$longitude&key=$googleMapsApiKey';

    final response = await http.get(Uri.parse(mapUrl));
    if (response.statusCode != 200) {
      // fallback: upload original photo
      return uploadFile(photoFile, 'reports/$reportId/photo.jpg');
    }
    final mapImg = img.decodeImage(response.bodyBytes);
    if (mapImg == null) {
      return uploadFile(photoFile, 'reports/$reportId/photo.jpg');
    }

    // 2: load photo and draw map as overlay
    final photoBytes = await photoFile.readAsBytes();
    final photoImg = img.decodeImage(photoBytes);
    if (photoImg == null) return uploadFile(photoFile, 'reports/$reportId/photo.jpg');

    // make resized map (about 30% width of photo)
    final mapWidth = (photoImg.width * 0.35).toInt();
    final resizedMap = img.copyResize(mapImg, width: mapWidth);

    // add a small semi-transparent background rectangle under map for readability
    final margin = 10;
    final dstX = photoImg.width - resizedMap.width - margin;
    final dstY = photoImg.height - resizedMap.height - margin;

    // draw a rounded rectangle background (simple filled rectangle)
    img.fillRect(photoImg, dstX - 6, dstY - 6, dstX + resizedMap.width + 6,
        dstY + resizedMap.height + 6, img.getColor(255, 255, 255, 150));

    // composite map onto photo
    img.copyInto(photoImg, resizedMap, dstX: dstX, dstY: dstY);

    // 3: encode and save temporary stamped file
    final stampedBytes = img.encodeJpg(photoImg, quality: 85);
    final tmpDir = await getTemporaryDirectory();
    final stampedFile = File('${tmpDir.path}/stamped_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await stampedFile.writeAsBytes(stampedBytes);

    // 4: upload stamped file
    final uploadedUrl = await uploadFile(stampedFile, 'reports/$reportId/photo.jpg');

    // delete temp file optionally
    try {
      if (await stampedFile.exists()) await stampedFile.delete();
    } catch (_) {}

    return uploadedUrl;
  }
}