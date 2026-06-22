import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/post_model.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // Get current user data
  Future<Map<String, dynamic>?> getCurrentUserData() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data();
  }

  // Create a post
  Future<void> createPost({
    required String content,
    required String type,
    required int sem,
    required String division,
    required String username,
    String? mediaUrl,
    String? mediaType,
  }) async {
    final uid = _auth.currentUser!.uid;
    await _db.collection('posts').add({
      'authorId': uid,
      'username': username,
      'sem': sem,
      'division': division,
      'content': content,
      'type': type,
      'mediaUrl': mediaUrl,
      'mediaType': mediaType,
      'likes': [],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Get posts for user's sem and division
  Stream<List<PostModel>> getPostsForGroup(int sem, String division) {
    return _db
        .collection('posts')
        .where('sem', isEqualTo: sem)
        .where('division', isEqualTo: division)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => PostModel.fromDoc(d)).toList());
  }

  // Get all posts
  Stream<List<PostModel>> getAllPosts() {
    return _db
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => PostModel.fromDoc(d)).toList());
  }

  // Toggle like on a post
  Future<void> toggleLike(String postId, List<String> currentLikes) async {
    final uid = _auth.currentUser!.uid;
    if (currentLikes.contains(uid)) {
      await _db.collection('posts').doc(postId).update({
        'likes': FieldValue.arrayRemove([uid])
      });
    } else {
      await _db.collection('posts').doc(postId).update({
        'likes': FieldValue.arrayUnion([uid])
      });
    }
  }

  // Delete a post
  Future<void> deletePost(String postId) async {
    await _db.collection('posts').doc(postId).delete();
  }

  // Follow a user
  Future<void> followUser(String targetUserId) async {
    final uid = _auth.currentUser!.uid;
    await _db.collection('users').doc(uid).update({
      'following': FieldValue.arrayUnion([targetUserId])
    });
    await _db.collection('users').doc(targetUserId).update({
      'followers': FieldValue.arrayUnion([uid])
    });
  }

  // Unfollow a user
  Future<void> unfollowUser(String targetUserId) async {
    final uid = _auth.currentUser!.uid;
    await _db.collection('users').doc(uid).update({
      'following': FieldValue.arrayRemove([targetUserId])
    });
    await _db.collection('users').doc(targetUserId).update({
      'followers': FieldValue.arrayRemove([uid])
    });
  }

  // Check if following
  Future<bool> isFollowing(String targetUserId) async {
    final uid = _auth.currentUser!.uid;
    final doc = await _db.collection('users').doc(uid).get();
    final data = doc.data();
    final following = List<String>.from(data?['following'] ?? []);
    return following.contains(targetUserId);
  }

  // Get following list
  Future<List<String>> getFollowing() async {
    final uid = _auth.currentUser!.uid;
    final doc = await _db.collection('users').doc(uid).get();
    final data = doc.data();
    return List<String>.from(data?['following'] ?? []);
  }

  // Get posts from followed users
  Stream<List<PostModel>> getFollowingPosts(List<String> followingIds) {
    if (followingIds.isEmpty) {
      return Stream.value([]);
    }
    return _db
        .collection('posts')
        .where('authorId', whereIn: followingIds)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => PostModel.fromDoc(d)).toList());
  }

  // Add a story
  Future<void> addStory({
    required String mediaUrl,
    required String mediaType,
    required String username,
  }) async {
    final uid = _auth.currentUser!.uid;
    final expiresAt = DateTime.now().add(const Duration(hours: 24));
    await _db.collection('stories').add({
      'authorId': uid,
      'username': username,
      'mediaUrl': mediaUrl,
      'mediaType': mediaType,
      'createdAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(expiresAt),
      'viewers': [],
    });
  }

  // Get active stories
  Stream<QuerySnapshot> getStories() {
    final now = Timestamp.now();
    return _db
        .collection('stories')
        .where('expiresAt', isGreaterThan: now)
        .orderBy('expiresAt', descending: true)
        .snapshots();
  }

  // Mark story as viewed
  Future<void> markStoryViewed(String storyId) async {
    final uid = _auth.currentUser!.uid;
    await _db.collection('stories').doc(storyId).update({
      'viewers': FieldValue.arrayUnion([uid])
    });
  }

  // Delete a story
  Future<void> deleteStory(String storyId) async {
    await _db.collection('stories').doc(storyId).delete();
  }
}