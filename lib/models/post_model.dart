import 'package:cloud_firestore/cloud_firestore.dart';

class PostModel {
  final String id;
  final String authorId;
  final String username;
  final int sem;
  final String division;
  final String content;
  final String type;
  final String? mediaUrl;
  final String? mediaType; // 'image' or 'video'
  final List<String> likes;
  final DateTime createdAt;

  PostModel({
    required this.id,
    required this.authorId,
    required this.username,
    required this.sem,
    required this.division,
    required this.content,
    required this.type,
    this.mediaUrl,
    this.mediaType,
    required this.likes,
    required this.createdAt,
  });

  factory PostModel.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PostModel(
      id: doc.id,
      authorId: data['authorId'] ?? '',
      username: data['username'] ?? 'anonymous',
      sem: data['sem'] ?? 1,
      division: data['division'] ?? 'A',
      content: data['content'] ?? '',
      type: data['type'] ?? 'text',
      mediaUrl: data['mediaUrl'],
      mediaType: data['mediaType'],
      likes: List<String>.from(data['likes'] ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}