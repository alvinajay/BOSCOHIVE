import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/story_model.dart';
import '../services/firestore_service.dart';
import '../widgets/video_player_widget.dart';

class StoryViewerScreen extends StatefulWidget {
  final List<StoryModel> stories;
  final int initialIndex;

  const StoryViewerScreen({
    super.key,
    required this.stories,
    required this.initialIndex,
  });

  @override
  State<StoryViewerScreen> createState() => _StoryViewerScreenState();
}

class _StoryViewerScreenState extends State<StoryViewerScreen>
    with SingleTickerProviderStateMixin {
  late int _currentIndex;
  late AnimationController _progressController;
  final _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _nextStory();
      }
    });
    _startStory();
  }

  void _startStory() {
    _progressController.reset();
    _progressController.forward();
    _firestoreService.markStoryViewed(widget.stories[_currentIndex].id);
  }

  void _nextStory() {
    if (_currentIndex < widget.stories.length - 1) {
      setState(() => _currentIndex++);
      _startStory();
    } else {
      Navigator.pop(context);
    }
  }

  void _prevStory() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
      _startStory();
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final story = widget.stories[_currentIndex];
    final isMe = story.authorId == FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTapDown: (details) {
          final screenWidth = MediaQuery.of(context).size.width;
          if (details.globalPosition.dx < screenWidth / 2) {
            _prevStory();
          } else {
            _nextStory();
          }
        },
        child: Stack(
          children: [
            // Story content
            Center(
              child: story.mediaType == 'image'
                  ? Image.network(
                story.mediaUrl,
                fit: BoxFit.contain,
                width: double.infinity,
                height: double.infinity,
              )
                  : VideoPlayerWidget(
                key: ValueKey(story.mediaUrl),
                videoUrl: story.mediaUrl,
              ),
            ),
            // Progress bars
            Positioned(
              top: MediaQuery.of(context).padding.top + 8,
              left: 8,
              right: 8,
              child: Row(
                children: List.generate(widget.stories.length, (index) {
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: index < _currentIndex
                            ? Container(height: 3, color: Colors.white)
                            : index == _currentIndex
                            ? AnimatedBuilder(
                          animation: _progressController,
                          builder: (context, child) {
                            return LinearProgressIndicator(
                              value: _progressController.value,
                              backgroundColor:
                              Colors.white.withOpacity(0.4),
                              valueColor:
                              const AlwaysStoppedAnimation(
                                  Colors.white),
                              minHeight: 3,
                            );
                          },
                        )
                            : Container(
                            height: 3,
                            color: Colors.white.withOpacity(0.4)),
                      ),
                    ),
                  );
                }),
              ),
            ),
            // Header
            Positioned(
              top: MediaQuery.of(context).padding.top + 20,
              left: 12,
              right: 12,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xFF7C5CBF),
                    child: Text(
                      story.username[0].toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('@${story.username}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold)),
                  const Spacer(),
                  // Delete button for own stories
                  if (isMe)
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.white),
                      onPressed: () async {
                        await _firestoreService
                            .deleteStory(story.id);
                        if (!mounted) return;
                        Navigator.pop(context);
                      },
                    ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // View count for own stories
            if (isMe)
              Positioned(
                bottom: 40,
                left: 16,
                child: Row(
                  children: [
                    const Icon(Icons.remove_red_eye,
                        color: Colors.white70, size: 16),
                    const SizedBox(width: 4),
                    Text('${story.viewers.length} views',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}