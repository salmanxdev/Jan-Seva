// lib/services/media_service.dart
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

class MediaService {
  final ImagePicker _picker = ImagePicker();
  final Record _recorder = Record();
  String? _currentRecordingPath;

  Future<File?> pickImage({bool fromCamera = true}) async {
    final XFile? xfile = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 85,
    );
    if (xfile == null) return null;
    return File(xfile.path);
  }

  Future<File?> pickVideo({bool fromCamera = true}) async {
    final XFile? xfile = await _picker.pickVideo(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxDuration: const Duration(seconds: 120),
    );
    if (xfile == null) return null;
    return File(xfile.path);
  }

  Future<bool> startRecording() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) return false;
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    _currentRecordingPath = path;
    await _recorder.start(path: path, encoder: AudioEncoder.AAC);
    return true;
  }

  Future<File?> stopRecording() async {
    if (!await _recorder.isRecording()) return null;
    await _recorder.stop();
    if (_currentRecordingPath == null) return null;
    final f = File(_currentRecordingPath!);
    return f.existsSync() ? f : null;
  }

  Future<void> cancelRecording() async {
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }
    _currentRecordingPath = null;
  }
}