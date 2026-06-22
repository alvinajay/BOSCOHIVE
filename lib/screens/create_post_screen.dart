import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/firestore_service.dart';
import '../services/cloudinary_service.dart';

class CreatePostScreen extends StatefulWidget {
  final int sem;
  final String division;
  final String username;

  const CreatePostScreen({
    super.key,
    required this.sem,
    required this.division,
    required this.username,
  });

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _contentController = TextEditingController();
  final _firestoreService = FirestoreService();
  final _picker = ImagePicker();
  String _selectedType = 'text';
  bool _loading = false;
  File? _selectedMedia;
  String? _mediaType; // 'image' or 'video'

  final List<Map<String, dynamic>> _types = [
    {'label': '💬 Text', 'value': 'text'},
    {'label': '😂 Meme', 'value': 'meme'},
    {'label': '📚 Note', 'value': 'note'},
    {'label': '📢 Announcement', 'value': 'announcement'},
    {'label': '📝 Exams', 'value': 'Exams'},
    {'label': '🍽️ Mess', 'value': 'Mess'},
    {'label': '🏠 Hostel', 'value': 'Hostel'},
    {'label': '👨‍🏫 Profs', 'value': 'Profs'},
  ];

  void _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (picked != null) {
      setState(() {
        _selectedMedia = File(picked.path);
        _mediaType = 'image';
      });
    }
  }

  void _pickVideo() async {
    final picked = await _picker.pickVideo(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedMedia = File(picked.path);
        _mediaType = 'video';
      });
    }
  }

  void _takePhoto() async {
    final picked = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );
    if (picked != null) {
      setState(() {
        _selectedMedia = File(picked.path);
        _mediaType = 'image';
      });
    }
  }

  void _post() async {
    if (_contentController.text.trim().isEmpty && _selectedMedia == null) {
      return;
    }
    setState(() => _loading = true);

    String? mediaUrl;

    // Upload media if selected
    if (_selectedMedia != null) {
      if (_mediaType == 'image') {
        mediaUrl = await CloudinaryService.uploadImage(_selectedMedia!);
      } else {
        mediaUrl = await CloudinaryService.uploadVideo(_selectedMedia!);
      }
    }

    await _firestoreService.createPost(
      content: _contentController.text.trim(),
      type: _selectedType,
      sem: widget.sem,
      division: widget.division,
      username: widget.username,
      mediaUrl: mediaUrl,
      mediaType: _mediaType,
    );

    setState(() => _loading = false);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F1A),
        title: const Text('Create Post',
            style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
            child: ElevatedButton(
              onPressed: _loading ? null : _post,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C5CBF),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
              child: _loading
                  ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2))
                  : const Text('Post',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User info
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF7C5CBF),
                  child: Text(widget.username[0].toUpperCase(),
                      style: const TextStyle(color: Colors.white)),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('@${widget.username}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                    Text('Sem ${widget.sem} · Div ${widget.division}',
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Text input
            TextField(
              controller: _contentController,
              maxLines: 4,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Share something with your class...',
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
              ),
            ),
            // Media preview
            if (_selectedMedia != null) ...[
              const SizedBox(height: 12),
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _mediaType == 'image'
                        ? Image.file(_selectedMedia!,
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover)
                        : Container(
                      height: 200,
                      width: double.infinity,
                      color: Colors.black,
                      child: const Center(
                        child: Icon(Icons.play_circle,
                            color: Colors.white, size: 60),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _selectedMedia = null;
                        _mediaType = null;
                      }),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            // Post type chips
            const Text('Category:',
                style: TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _types.map((t) {
                final isSelected = _selectedType == t['value'];
                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedType = t['value']),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF7C5CBF)
                          : const Color(0xFF1A1A2E),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(t['label'],
                        style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey,
                            fontSize: 13)),
                  ),
                );
              }).toList(),
            ),
            const Spacer(),
            // Media buttons
            const Divider(color: Colors.white10),
            Row(
              children: [
                IconButton(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image_outlined,
                      color: Color(0xFF7C5CBF)),
                  tooltip: 'Pick Image',
                ),
                IconButton(
                  onPressed: _takePhoto,
                  icon: const Icon(Icons.camera_alt_outlined,
                      color: Color(0xFF7C5CBF)),
                  tooltip: 'Take Photo',
                ),
                IconButton(
                  onPressed: _pickVideo,
                  icon: const Icon(Icons.videocam_outlined,
                      color: Color(0xFF7C5CBF)),
                  tooltip: 'Pick Video',
                ),
                const Spacer(),
                if (_loading)
                  const Text('Uploading...',
                      style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}