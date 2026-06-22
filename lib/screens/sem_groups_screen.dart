import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'group_chat_screen.dart';

class SemGroupsScreen extends StatefulWidget {
  final int sem;
  final String division;

  const SemGroupsScreen(
      {super.key, required this.sem, required this.division});

  @override
  State<SemGroupsScreen> createState() => _SemGroupsScreenState();
}

class _SemGroupsScreenState extends State<SemGroupsScreen> {
  final _db = FirebaseFirestore.instance;
  Map<int, int> _semCounts = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  void _loadCounts() async {
    final snapshot = await _db.collection('users').get();
    final Map<int, int> counts = {};
    for (var doc in snapshot.docs) {
      final data = doc.data();
      final sem = data['sem'] as int?;
      if (sem != null) {
        counts[sem] = (counts[sem] ?? 0) + 1;
      }
    }
    if (mounted) {
      setState(() {
        _semCounts = counts;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F1A),
        title: const Text('Sem Groups',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {},
          )
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Your group banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF7C5CBF).withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: const Color(0xFF7C5CBF).withOpacity(0.3)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF7C5CBF),
                  child: Text(
                    'S${widget.sem}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        "You're in Sem ${widget.sem} · Div ${widget.division}",
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                    const Text(
                        'Auto-added based on your college email',
                        style: TextStyle(
                            color: Colors.grey, fontSize: 12)),
                  ],
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C5CBF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('Sem ${widget.sem}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('YOUR GROUP',
              style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1)),
          const SizedBox(height: 12),
          _buildGroupCard(
            semNumber: widget.sem,
            division: widget.division,
            isJoined: true,
            members: _semCounts[widget.sem] ?? 0,
          ),
          const SizedBox(height: 24),
          const Text('OTHER SEMESTERS',
              style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1)),
          const SizedBox(height: 12),
          ...List.generate(8, (i) {
            final s = i + 1;
            if (s == widget.sem) return const SizedBox();
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildGroupCard(
                semNumber: s,
                division: widget.division,
                isJoined: false,
                members: _semCounts[s] ?? 0,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildGroupCard({
    required int semNumber,
    required String division,
    required bool isJoined,
    required int members,
  }) {
    return GestureDetector(
      onTap: () {
        if (semNumber != widget.sem) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  '🔒 You can only access your own sem group chat!'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 2),
            ),
          );
          return;
        }
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GroupChatScreen(
              sem: semNumber,
              division: division,
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(16),
          border: isJoined
              ? Border.all(
              color: const Color(0xFF7C5CBF).withOpacity(0.5))
              : null,
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C5CBF).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.book,
                      color: Color(0xFF7C5CBF)),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Semester $semNumber · Div $division',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                    Text(
                        isJoined
                            ? 'Notes, doubts, resources'
                            : 'Read-only access',
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 12)),
                  ],
                ),
                const Spacer(),
                if (isJoined)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF7C5CBF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('Joined',
                        style: TextStyle(
                            color: Colors.white, fontSize: 12)),
                  )
                else
                  const Icon(Icons.lock_outline, color: Colors.red),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _stat('$members', 'Members'),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: isJoined
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isJoined
                            ? Icons.chat_bubble_outline
                            : Icons.lock_outline,
                        color: isJoined ? Colors.green : Colors.red,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isJoined ? 'Open Chat' : 'Locked',
                        style: TextStyle(
                          color: isJoined ? Colors.green : Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        Text(label,
            style: const TextStyle(color: Colors.grey, fontSize: 11)),
      ],
    );
  }
}