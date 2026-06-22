import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/firestore_service.dart';
import '../services/cloudinary_service.dart';

class AddStoryScreen extends StatefulWidget {
  final String username;

  const AddStoryScreen({super.key, required this.username});

  @override
  State<AddStoryScreen> createState() => _AddStoryScreenState();
}

class _AddStoryScreenState extends State<AddStoryScreen> {
  final _picker = ImagePicker();
  File? _selectedMedia;
  String? _mediaType;
  bool _uploading = false;

  void _pickImage() async {
    final picked = await _picker.pickImage(
        source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) {
      setState(() {
        _selectedMedia = File(picked.path);
        _mediaType = 'image';
      });
    }
  }

  void _takePhoto() async {
    final picked = await _picker.pickImage(
        source: ImageSource.camera, imageQuality: 80);
    if (picked != null) {
      setState(() {
        _selectedMedia = File(picked.path);
        _mediaType = 'image';
      });
    }
  }

  void _pickVideo() async {
    setState(() {
      _selectedMedia = null;
      _mediaType = null;
    });
    final picked = await _picker.pickVideo(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedMedia = File(picked.path);
        _mediaType = 'video';
      });
    }
  }

  void _uploadStory() async {
    if (_selectedMedia == null) return;
    setState(() => _uploading = true);

    String? mediaUrl;
    if (_mediaType == 'image') {
      mediaUrl = await CloudinaryService.uploadImage(_selectedMedia!);
    } else {
      mediaUrl = await CloudinaryService.uploadVideo(_selectedMedia!);
    }

    if (mediaUrl != null) {
      await FirestoreService().addStory(
        mediaUrl: mediaUrl,
        mediaType: _mediaType!,
        username: widget.username,
      );
    }

    setState(() => _uploading = false);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Add Story',
            style: TextStyle(color: Colors.white)),
        actions: [
          if (_selectedMedia != null)
            TextButton(
              onPressed: _uploading ? null : _uploadStory,
              child: _uploading
                  ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2))
                  : const Text('Share',
                  style: TextStyle(
                      color: Color(0xFF7C5CBF),
                      fontWeight: FontWeight.bold,
                      fontSize: 16)),
            ),
        ],
      ),
      body: _selectedMedia == null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Add to your story',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Share a photo or video',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _mediaButton(
                    Icons.image_outlined, 'Gallery', _pickImage),
                const SizedBox(width: 24),
                _mediaButton(
                    Icons.camera_alt_outlined, 'Camera', _takePhoto),
                const SizedBox(width: 24),
                _mediaButton(
                    Icons.videocam_outlined, 'Video', _pickVideo),
              ],
            ),
          ],
        ),
      )
          : Stack(
        children: [
          Center(
            child: _mediaType == 'image'
                ? Image.file(_selectedMedia!, fit: BoxFit.contain)
                : Container(
              color: Colors.black,
              child: const Center(
                child: Icon(Icons.play_circle,
                    color: Colors.white, size: 80),
              ),
            ),
          ),
          if (_uploading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                        color: Color(0xFF7C5CBF)),
                    SizedBox(height: 16),
                    Text('Uploading story...',
                        style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _mediaButton(
      IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              shape: BoxShape.circle,
              border: Border.all(
                  color: const Color(0xFF7C5CBF).withOpacity(0.5)),
            ),
            child: Icon(icon, color: const Color(0xFF7C5CBF), size: 30),
          ),
          const SizedBox(height: 8),
          Text(label,
              style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}