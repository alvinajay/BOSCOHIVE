import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/story_model.dart';
import '../services/firestore_service.dart';
import '../screens/story_viewer_screen.dart';
import '../screens/add_story_screen.dart';

class StoriesBar extends StatelessWidget {
  final String username;

  const StoriesBar({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return SizedBox(
      height: 90,
      child: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService().getStories(),
        builder: (context, snapshot) {
          // Group stories by user
          Map<String, List<StoryModel>> storiesByUser = {};
          bool myStoryExists = false;

          if (snapshot.hasData) {
            for (var doc in snapshot.data!.docs) {
              final story = StoryModel.fromDoc(doc);
              if (story.authorId == uid) myStoryExists = true;
              storiesByUser.putIfAbsent(story.authorId, () => []);
              storiesByUser[story.authorId]!.add(story);
            }
          }

          return ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              // Add story button
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddStoryScreen(username: username),
                    ),
                  ),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: myStoryExists
                                ? const Color(0xFF7C5CBF)
                                : const Color(0xFF1A1A2E),
                            child: Text(
                              username[0].toUpperCase(),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: Color(0xFF7C5CBF),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.add,
                                  color: Colors.white, size: 14),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text('Your Story',
                          style: TextStyle(
                              color: Colors.grey, fontSize: 11)),
                    ],
                  ),
                ),
              ),
              // Other users' stories
              ...storiesByUser.entries
                  .where((e) => e.key != uid)
                  .map((entry) {
                final stories = entry.value;
                final firstStory = stories.first;
                final hasUnviewed =
                !firstStory.viewers.contains(uid);

                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StoryViewerScreen(
                          stories: stories,
                          initialIndex: 0,
                        ),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: hasUnviewed
                                ? const LinearGradient(
                              colors: [
                                Color(0xFF7C5CBF),
                                Color(0xFF9B6DFF),
                              ],
                            )
                                : null,
                            color: hasUnviewed
                                ? null
                                : Colors.grey.withOpacity(0.3),
                          ),
                          child: CircleAvatar(
                            radius: 28,
                            backgroundColor: const Color(0xFF1A1A2E),
                            child: Text(
                              firstStory.username[0].toUpperCase(),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          firstStory.username,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ],
          );
        },
      ),
    );
  }
}