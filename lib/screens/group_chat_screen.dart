import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import '../services/firestore_service.dart';
import '../services/cloudinary_service.dart';
import '../widgets/video_player_widget.dart';

class GroupChatScreen extends StatefulWidget {
  final int sem;
  final String division;

  const GroupChatScreen({
    super.key,
    required this.sem,
    required this.division,
  });

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final _messageController = TextEditingController();
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  final _picker = ImagePicker();
  final _firestoreService = FirestoreService();
  final _scrollController = ScrollController();

  String? _username;
  bool _sending = false;
  File? _selectedMedia;
  String? _mediaType;

  String get _chatId => 'sem_${widget.sem}_div_${widget.division}';

  @override
  void initState() {
    super.initState();
    _loadUsername();
  }

  void _loadUsername() async {
    final data = await _firestoreService.getCurrentUserData();
    if (mounted) setState(() => _username = data?['username'] ?? 'anonymous');
  }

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

  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty && _selectedMedia == null) return;
    setState(() => _sending = true);

    String? mediaUrl;
    if (_selectedMedia != null) {
      if (_mediaType == 'image') {
        mediaUrl = await CloudinaryService.uploadImage(_selectedMedia!);
      } else {
        mediaUrl = await CloudinaryService.uploadVideo(_selectedMedia!);
      }
    }

    await _db
        .collection('chats')
        .doc(_chatId)
        .collection('messages')
        .add({
      'senderId': _auth.currentUser!.uid,
      'username': _username,
      'text': _messageController.text.trim(),
      'mediaUrl': mediaUrl,
      'mediaType': _mediaType,
      'createdAt': FieldValue.serverTimestamp(),
    });

    _messageController.clear();
    setState(() {
      _sending = false;
      _selectedMedia = null;
      _mediaType = null;
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _deleteMessage(String messageId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('Delete Message',
            style: TextStyle(color: Colors.white)),
        content: const Text(
            'Are you sure you want to delete this message?',
            style: TextStyle(color: Colors.grey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _db
          .collection('chats')
          .doc(_chatId)
          .collection('messages')
          .doc(messageId)
          .delete();
    }
  }

  Widget _buildMessage(String messageId, Map<String, dynamic> data) {
    final isMe = data['senderId'] == _auth.currentUser?.uid;
    final username = data['username'] ?? 'anonymous';
    final text = data['text'] ?? '';
    final mediaUrl = data['mediaUrl'];
    final mediaType = data['mediaType'];

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: isMe ? () => _deleteMessage(messageId) : null,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          decoration: BoxDecoration(
            color: isMe
                ? const Color(0xFF7C5CBF)
                : const Color(0xFF1A1A2E),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: Radius.circular(isMe ? 16 : 4),
              bottomRight: Radius.circular(isMe ? 4 : 16),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isMe)
                  Text('@$username',
                      style: const TextStyle(
                          color: Color(0xFF7C5CBF),
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                if (!isMe) const SizedBox(height: 4),
                if (text.isNotEmpty)
                  Text(text,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 14)),
                if (mediaUrl != null) ...[
                  if (text.isNotEmpty) const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: mediaType == 'image'
                        ? Image.network(
                      mediaUrl,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          height: 150,
                          color: Colors.black26,
                          child: const Center(
                            child: CircularProgressIndicator(
                                color: Color(0xFF7C5CBF)),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stack) =>
                          Container(
                            height: 150,
                            color: Colors.black,
                            child: const Center(
                              child: Icon(Icons.broken_image,
                                  color: Colors.grey, size: 40),
                            ),
                          ),
                    )
                        : VideoPlayerWidget(
                      key: ValueKey(mediaUrl),
                      videoUrl: mediaUrl,
                    ),
                  ),
                ],
                if (isMe) ...[
                  const SizedBox(height: 4),
                  const Text('Hold to delete',
                      style: TextStyle(
                          color: Colors.white38, fontSize: 9)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A2E),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFF7C5CBF),
              radius: 18,
              child: Text(
                'S${widget.sem}',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Sem ${widget.sem} · Div ${widget.division}',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
                const Text('Group Chat',
                    style:
                    TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _db
                  .collection('chats')
                  .doc(_chatId)
                  .collection('messages')
                  .orderBy('createdAt', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                      child: CircularProgressIndicator());
                }
                final messages = snapshot.data!.docs;
                if (messages.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('👋', style: TextStyle(fontSize: 50)),
                        SizedBox(height: 16),
                        Text('No messages yet!',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18)),
                        SizedBox(height: 8),
                        Text('Start the conversation!',
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final doc = messages[index];
                    final data = doc.data() as Map<String, dynamic>;
                    return _buildMessage(doc.id, data);
                  },
                );
              },
            ),
          ),
          // Media preview
          if (_selectedMedia != null)
            Container(
              padding: const EdgeInsets.all(8),
              color: const Color(0xFF1A1A2E),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: _mediaType == 'image'
                        ? Image.file(_selectedMedia!,
                        height: 100, fit: BoxFit.cover)
                        : Container(
                      height: 100,
                      color: Colors.black,
                      child: const Center(
                        child: Icon(Icons.play_circle,
                            color: Colors.white, size: 40),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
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
                            color: Colors.white, size: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // Input bar
          Container(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
            decoration: const BoxDecoration(
              color: Color(0xFF1A1A2E),
              border: Border(top: BorderSide(color: Colors.white10)),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image_outlined,
                      color: Color(0xFF7C5CBF)),
                ),
                IconButton(
                  onPressed: _takePhoto,
                  icon: const Icon(Icons.camera_alt_outlined,
                      color: Color(0xFF7C5CBF)),
                ),
                IconButton(
                  onPressed: _pickVideo,
                  icon: const Icon(Icons.videocam_outlined,
                      color: Color(0xFF7C5CBF)),
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle: const TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: const Color(0xFF0F0F1A),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sending ? null : _sendMessage,
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: Color(0xFF7C5CBF),
                      shape: BoxShape.circle,
                    ),
                    child: _sending
                        ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.send,
                        color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}