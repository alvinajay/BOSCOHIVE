import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';
import '../models/post_model.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;
  final String username;

  const UserProfileScreen({
    super.key,
    required this.userId,
    required this.username,
  });

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _firestoreService = FirestoreService();
  bool _isFollowing = false;
  bool _loading = true;
  Map<String, dynamic>? _userdata;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final following = await _firestoreService.isFollowing(widget.userId);
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.userId)
        .get();
    if (mounted) {
      setState(() {
        _isFollowing = following;
        _userdata = doc.data();
        _loading = false;
      });
    }
  }

  void _toggleFollow() async {
    if (_isFollowing) {
      await _firestoreService.unfollowUser(widget.userId);
    } else {
      await _firestoreService.followUser(widget.userId);
    }
    setState(() => _isFollowing = !_isFollowing);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F1A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('@${widget.username}',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Profile header
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: const Color(0xFF7C5CBF),
                  child: Text(
                    widget.username[0].toUpperCase(),
                    style: const TextStyle(
                        fontSize: 32,
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                Text('@${widget.username}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                    'Sem ${_userdata?['sem']} · Division ${_userdata?['division']}',
                    style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
                // Follow stats
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _stat(
                      '${(_userdata?['followers'] as List?)?.length ?? 0}',
                      'Followers',
                    ),
                    const SizedBox(width: 32),
                    _stat(
                      '${(_userdata?['following'] as List?)?.length ?? 0}',
                      'Following',
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Follow button
                if (widget.userId !=
                    FirebaseAuth.instance.currentUser?.uid)
                  GestureDetector(
                    onTap: _toggleFollow,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 10),
                      decoration: BoxDecoration(
                        color: _isFollowing
                            ? Colors.transparent
                            : const Color(0xFF7C5CBF),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: const Color(0xFF7C5CBF)),
                      ),
                      child: Text(
                        _isFollowing ? 'Unfollow' : 'Follow',
                        style: TextStyle(
                          color: _isFollowing
                              ? const Color(0xFF7C5CBF)
                              : Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(color: Colors.white10),
          // User's posts
          Expanded(
            child: StreamBuilder<List<PostModel>>(
              stream: _firestoreService.getAllPosts(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(
                      child: CircularProgressIndicator());
                }
                final posts = snapshot.data!
                    .where((p) => p.authorId == widget.userId)
                    .toList();
                if (posts.isEmpty) {
                  return const Center(
                    child: Text('No posts yet',
                        style: TextStyle(color: Colors.grey)),
                  );
                }
                return ListView.builder(
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    return Container(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A2E),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding:
                                const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF7C5CBF)
                                      .withOpacity(0.2),
                                  borderRadius:
                                  BorderRadius.circular(10),
                                ),
                                child: Text(post.type,
                                    style: const TextStyle(
                                        color: Color(0xFF7C5CBF),
                                        fontSize: 11)),
                              ),
                              const Spacer(),
                              Text('${post.likes.length} likes',
                                  style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12)),
                            ],
                          ),
                          if (post.content.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(post.content,
                                style: const TextStyle(
                                    color: Colors.white)),
                          ],
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        Text(label,
            style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}