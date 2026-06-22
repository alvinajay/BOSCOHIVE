import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import '../models/post_model.dart';
import '../widgets/video_player_widget.dart';
import '../widgets/stories_bar.dart';
import 'create_post_screen.dart';
import 'login_screen.dart';
import 'sem_groups_screen.dart';
import 'profile_screen.dart';
import 'comments_screen.dart';
import 'user_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _firestoreService = FirestoreService();
  Map<String, dynamic>? _userData;
  int _bottomNavIndex = 0;
  String _selectedCategory = 'Hot';

  final List<Map<String, String>> _categories = [
    {'label': '🔥 Hot', 'value': 'Hot'},
    {'label': '📝 Exams', 'value': 'Exams'},
    {'label': '🍽️ Mess', 'value': 'Mess'},
    {'label': '🏠 Hostel', 'value': 'Hostel'},
    {'label': '👨‍🏫 Profs', 'value': 'Profs'},
    {'label': '😂 Memes', 'value': 'meme'},
    {'label': '📚 Notes', 'value': 'note'},
  ];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() async {
    try {
      final data = await _firestoreService.getCurrentUserData();
      if (mounted) setState(() => _userData = data);
    } catch (e) {
      print('Error loading user: $e');
    }
  }

  void _logout() {
    FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  Widget _buildPostCard(PostModel post) {
    final isMyPost =
        post.authorId == FirebaseAuth.instance.currentUser?.uid;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header — tappable to view profile
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => UserProfileScreen(
                        userId: post.authorId,
                        username: post.username,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFF7C5CBF),
                        radius: 20,
                        child: Text(
                          post.username[0].toUpperCase(),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(post.username,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontSize: 14)),
                          Text(
                              'Sem ${post.sem} · Div ${post.division}',
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C5CBF).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: const Color(0xFF7C5CBF).withOpacity(0.5)),
                  ),
                  child: Text(
                    post.type,
                    style: const TextStyle(
                        color: Color(0xFF7C5CBF), fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Content
            if (post.content.isNotEmpty)
              Text(post.content,
                  style: const TextStyle(
                      fontSize: 15, color: Colors.white)),
            // Media display
            if (post.mediaUrl != null) ...[
              const SizedBox(height: 12),
              post.mediaType == 'image'
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  post.mediaUrl!,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      height: 200,
                      color: const Color(0xFF0F0F1A),
                      child: const Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFF7C5CBF)),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stack) =>
                      Container(
                        height: 200,
                        color: const Color(0xFF0F0F1A),
                        child: const Center(
                          child: Icon(Icons.broken_image,
                              color: Colors.grey, size: 40),
                        ),
                      ),
                ),
              )
                  : VideoPlayerWidget(
                key: ValueKey(post.mediaUrl),
                videoUrl: post.mediaUrl!,
              ),
            ],
            const SizedBox(height: 16),
            // Like + Comments + Delete row
            Row(
              children: [
                // Like button
                GestureDetector(
                  onTap: () =>
                      _firestoreService.toggleLike(post.id, post.likes),
                  child: Row(
                    children: [
                      Icon(
                        post.likes.contains(
                            FirebaseAuth.instance.currentUser?.uid)
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: post.likes.contains(
                            FirebaseAuth.instance.currentUser?.uid)
                            ? Colors.red
                            : Colors.grey,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text('${post.likes.length}',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                // Comments button
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CommentsScreen(
                        postId: post.id,
                        postContent: post.content,
                      ),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.chat_bubble_outline,
                          color: Colors.grey, size: 20),
                      SizedBox(width: 4),
                      Text('Comments',
                          style: TextStyle(
                              color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ),
                const Spacer(),
                // Delete button
                if (isMyPost)
                  GestureDetector(
                    onTap: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          backgroundColor: const Color(0xFF1A1A2E),
                          title: const Text('Delete Post',
                              style: TextStyle(color: Colors.white)),
                          content: const Text(
                              'Are you sure you want to delete this post?',
                              style: TextStyle(color: Colors.grey)),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(context, false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(context, true),
                              child: const Text('Delete',
                                  style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        await _firestoreService.deletePost(post.id);
                      }
                    },
                    child: const Icon(Icons.delete_outline,
                        color: Colors.grey, size: 18),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeed() {
    if (_userData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final sem = _userData!['sem'] as int;
    final division = _userData!['division'] as String;
    final username = _userData!['username'] as String;

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            backgroundColor: const Color(0xFF0F0F1A),
            title: RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'campus',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                  ),
                  TextSpan(
                    text: 'app',
                    style: TextStyle(
                        color: Color(0xFF7C5CBF),
                        fontSize: 22,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.notifications_outlined,
                    color: Colors.white),
                onPressed: () {},
              ),
            ],
          ),
          // Stories bar
          SliverToBoxAdapter(
            child: StoriesBar(username: username),
          ),
          // Category chips
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 8),
              child: Row(
                children: _categories.map((cat) {
                  final isSelected = _selectedCategory == cat['value'];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(
                              () => _selectedCategory = cat['value']!),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF7C5CBF)
                              : const Color(0xFF1A1A2E),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          cat['label']!,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.grey,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          // Posts
          StreamBuilder<List<PostModel>>(
            stream: _firestoreService.getPostsForGroup(sem, division),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverToBoxAdapter(
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Column(
                        children: [
                          Text('🎓', style: TextStyle(fontSize: 50)),
                          SizedBox(height: 16),
                          Text('No posts yet!',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                          SizedBox(height: 8),
                          Text('Be the first to post something!',
                              style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                );
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) =>
                      _buildPostCard(snapshot.data![index]),
                  childCount: snapshot.data!.length,
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF7C5CBF),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CreatePostScreen(
              sem: sem,
              division: division,
              username: username,
            ),
          ),
        ),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sem = _userData?['sem'] as int? ?? 1;
    final division = _userData?['division'] as String? ?? 'A';
    final username = _userData?['username'] as String? ?? '';

    final screens = [
      _buildFeed(),
      const Center(
          child: Text('Search coming soon',
              style: TextStyle(color: Colors.white))),
      const SizedBox(),
      SemGroupsScreen(sem: sem, division: division),
      ProfileScreen(username: username, sem: sem, division: division),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      body: _bottomNavIndex == 2 ? _buildFeed() : screens[_bottomNavIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1A1A2E),
          border: Border(top: BorderSide(color: Colors.white10)),
        ),
        child: BottomNavigationBar(
          currentIndex: _bottomNavIndex == 2 ? 0 : _bottomNavIndex,
          onTap: (index) {
            if (index == 2) {
              if (_userData != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreatePostScreen(
                      sem: sem,
                      division: division,
                      username: username,
                    ),
                  ),
                );
              }
            } else {
              setState(() => _bottomNavIndex = index);
            }
          },
          backgroundColor: const Color(0xFF1A1A2E),
          selectedItemColor: const Color(0xFF7C5CBF),
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: 'Home'),
            BottomNavigationBarItem(
                icon: Icon(Icons.search), label: 'Search'),
            BottomNavigationBarItem(
                icon: Icon(Icons.add_circle,
                    color: Color(0xFF7C5CBF), size: 40),
                label: ''),
            BottomNavigationBarItem(
                icon: Icon(Icons.group_outlined),
                activeIcon: Icon(Icons.group),
                label: 'Sem Groups'),
            BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile'),
          ],
        ),
      ),
    );
  }
}