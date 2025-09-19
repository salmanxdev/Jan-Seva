import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class MediaService {
  final ImagePicker _picker = ImagePicker();
  final Record _recorder = Record();

  /// Pick an image (photo from camera or gallery)
  Future<File?> pickImage({bool fromCamera = true}) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 80,
    );
    return pickedFile != null ? File(pickedFile.path) : null;
  }

  /// Pick a video
  Future<File?> pickVideo({bool fromCamera = true}) async {
    final XFile? pickedFile = await _picker.pickVideo(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
    );
    return pickedFile != null ? File(pickedFile.path) : null;
  }

  /// Start recording audio
  Future<void> startRecording() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) throw Exception("No microphone permission");

    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _recorder.start(
      path: path,
      encoder: AudioEncoder.aacLc, // ✅ correct enum for record v4
    );
  }

  /// Stop recording and return the recorded file
  Future<File?> stopRecording() async {
    if (!await _recorder.isRecording()) return null;

    final path = await _recorder.stop();
    if (path == null) return null;

    return File(path);
  }

  /// Cancel ongoing recording
  Future<void> cancelRecording() async {
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }
  }
}