import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../services/media_service.dart';
import '../../../services/location_service.dart';
import '../../../services/storage_service.dart';
import '../../../services/report_service.dart';

const primaryBlue = Color(0xFF265EB9);

// Put your Maps API key here (later move to secure storage or backend)
const String kGoogleMapsApiKey = 'YOUR_GOOGLE_STATIC_MAPS_API_KEY';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _manualLocationController = TextEditingController();
  final _pincodeController = TextEditingController();
  String? _selectedCategory;

  final MediaService _mediaService = MediaService();
  final StorageService _storageService = StorageService();
  late final ReportService _reportService;

  File? _photoFile;
  File? _videoFile;
  File? _voiceFile;
  Position? _position;
  bool _isRecording = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _reportService = ReportService(_storageService);
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _manualLocationController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final f = await _mediaService.pickImage(fromCamera: true);
    if (f != null) {
      setState(() => _photoFile = f);
      final pos = await LocationService().getCurrentLocation();
      setState(() => _position = pos);
      if (pos == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('GPS not available — add manual location.')),
        );
      }
    }
  }

  Future<void> _pickVideo() async {
    final f = await _mediaService.pickVideo(fromCamera: true);
    if (f != null) setState(() => _videoFile = f);
  }

  Future<void> _toggleRecording() async {
    if (!_isRecording) {
      await _mediaService.startRecording();
      setState(() => _isRecording = true);
    } else {
      final recordedFile = await _mediaService.stopRecording();
      setState(() {
        _voiceFile = recordedFile;
        _isRecording = false;
      });
    }
  }

  Future<void> _fetchGpsNow() async {
    final pos = await LocationService().getCurrentLocation();
    setState(() => _position = pos);
    if (pos != null) {
      final addr = await LocationService().getAddressFromLatLng(pos.latitude, pos.longitude);
      if (addr != null) _manualLocationController.text = addr;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('GPS captured.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to get GPS.')),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      await _reportService.submitReport(
        category: _selectedCategory ?? 'Road',
        description: _descriptionController.text.trim(),
        photoFile: _photoFile,
        videoFile: _videoFile,
        voiceFile: _voiceFile,
        position: _position,
        manualLocation: _manualLocationController.text.trim(),
        areaPincode: _pincodeController.text.trim(),
        googleMapsApiKey: kGoogleMapsApiKey,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Report submitted successfully.')),
      );

      // Clear form
      setState(() {
        _descriptionController.clear();
        _manualLocationController.clear();
        _pincodeController.clear();
        _selectedCategory = null;
        _photoFile = null;
        _videoFile = null;
        _voiceFile = null;
        _position = null;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Submit failed: $e')),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.grey),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: primaryBlue, width: 1.5),
          borderRadius: BorderRadius.circular(30),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: primaryBlue, width: 2),
          borderRadius: BorderRadius.circular(30),
        ),
      );

  Widget _blueBox({required Widget child, required void Function() onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: primaryBlue,
          borderRadius: BorderRadius.circular(16),
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'Jan-Seva',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: primaryBlue,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Description
                const Text('PROBLEM DESCRIPTION',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter description' : null,
                  decoration: _inputDecoration('Write the description'),
                ),
                const SizedBox(height: 14),

                // Voice
                const Text('DESCRIPTION BY VOICE (OPTIONAL)',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _blueBox(
                  onTap: _toggleRecording,
                  child: Column(
                    children: [
                      Icon(
                        _isRecording ? Icons.stop : Icons.mic,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isRecording
                            ? 'Recording... tap to stop'
                            : 'Tap to record voice (optional)',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Media
                _blueBox(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (ctx) {
                        return SafeArea(
                          child: Wrap(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.camera_alt),
                                title: const Text('Take Photo'),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  _pickPhoto();
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.photo),
                                title: const Text('Pick Image from Gallery'),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  _mediaService.pickImage(fromCamera: false).then((f) {
                                    if (f != null) setState(() => _photoFile = f);
                                  });
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.videocam),
                                title: const Text('Record Video'),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  _pickVideo();
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.video_library),
                                title: const Text('Pick Video from Gallery'),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  _mediaService.pickVideo(fromCamera: false).then((f) {
                                    if (f != null) setState(() => _videoFile = f);
                                  });
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  child: Column(
                    children: [
                      const Icon(Icons.cloud_upload,
                          color: Colors.white, size: 44),
                      const SizedBox(height: 8),
                      const Text(
                        '- upload media -\nvideo (max 100mb)\njpeg / png (max 20mb)',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      if (_photoFile != null)
                        Text('Photo: ${_photoFile!.path.split('/').last}',
                            style: const TextStyle(color: Colors.white70)),
                      if (_videoFile != null)
                        Text('Video: ${_videoFile!.path.split('/').last}',
                            style: const TextStyle(color: Colors.white70)),
                      if (_voiceFile != null)
                        const Text('Voice recorded',
                            style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Location + GPS
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('LOCATION -',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _manualLocationController,
                            decoration:
                                _inputDecoration('Enter location or tap GPS'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _fetchGpsNow,
                      icon: const Icon(Icons.my_location, color: primaryBlue),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Pincode
                const Text('PINCODE -',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _pincodeController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration('Enter pincode'),
                ),
                const SizedBox(height: 12),

                // Category
                const Text('SELECT ISSUE CATEGORY -',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: _inputDecoration('Select category'),
                  items: ['Road', 'Light', 'Sanitation']
                      .map((c) =>
                          DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) => setState(() => _selectedCategory = val),
                  validator: (v) => v == null ? 'Select a category' : null,
                ),
                const SizedBox(height: 22),

                Center(
                  child: _isSubmitting
                      ? const CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 40, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Text('Submit Report',
                              style: TextStyle(color: Colors.white)),
                        ),
                ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }
}