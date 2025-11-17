import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/ai_service.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  final AIService _aiService = AIService();
  final TextEditingController _postCtrl = TextEditingController();
  bool _attachAI = false;
  String _aiText = "";
  bool _posting = false;
  String? _userId;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    _userId = user?.uid;
  }

  Future<void> _attachAIResponse() async {
    if (_postCtrl.text.trim().isEmpty) return;

    setState(() => _posting = true);
    try {
      final aiResponse = await _aiService.askAI(
          "Provide a concise sports-related comment based on: ${_postCtrl.text.trim()}");
      setState(() => _aiText = aiResponse);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error generating AI response: $e")));
    } finally {
      setState(() => _posting = false);
    }
  }

  Future<void> _submitPost() async {
    if (_postCtrl.text.trim().isEmpty) return;

    if (_attachAI && _posting) return;

    await FirebaseFirestore.instance.collection('posts').add({
      'user': 'You',
      'userId': _userId,
      'post': _attachAI && _aiText.isNotEmpty
          ? "${_postCtrl.text.trim()}\n\nAI: $_aiText"
          : _postCtrl.text.trim(),
      'timestamp': DateTime.now(),
      'votes': {}, // map of userId -> vote
    });

    _postCtrl.clear();
    setState(() {
      _aiText = "";
      _attachAI = false;
    });
  }

  Future<void> _vote(DocumentReference postRef, Map<String, dynamic> votes, int voteValue) async {
    if (_userId == null) return;

    final currentVote = votes[_userId] ?? 0;
    int newVote;

    if (currentVote == voteValue) {
      newVote = 0; // undo vote
    } else {
      newVote = voteValue; // upvote or downvote
    }

    votes[_userId!] = newVote;
    await postRef.update({'votes': votes});
  }

  int _countVotes(Map<String, dynamic> votes, int value) {
    return votes.values.where((v) => v == value).length;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // New Post
          TextField(
            controller: _postCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: "What's on your mind?",
              border: OutlineInputBorder(),
            ),
          ),
          Row(
            children: [
              Checkbox(
                value: _attachAI,
                onChanged: (val) async {
                  setState(() => _attachAI = val ?? false);
                  if (_attachAI) await _attachAIResponse();
                  if (!_attachAI) setState(() => _aiText = "");
                },
              ),
              const Text("Attach AI response"),
              const Spacer(),
              ElevatedButton(
                onPressed: _posting ? null : _submitPost,
                child: _posting
                    ? const CircularProgressIndicator()
                    : const Text("Post"),
              ),
            ],
          ),
          if (_aiText.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              margin: const EdgeInsets.only(top: 8, bottom: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[100],
              ),
              child: Text("AI Response: $_aiText"),
            ),

          const Divider(),

          // Feed
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('posts')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final posts = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: posts.length,
                  itemBuilder: (context, index) {
                    final post = posts[index];
                    final data = post.data()! as Map<String, dynamic>;
                    final votes = Map<String, dynamic>.from(data['votes'] ?? {});
                    final upvotes = _countVotes(votes, 1);
                    final downvotes = _countVotes(votes, -1);
                    final userVote = votes[_userId] ?? 0;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(child: Text(data['user'][0])),
                        title: Text(data['user']),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(data['post']),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                IconButton(
                                  icon: Icon(Icons.thumb_up,
                                      color: userVote == 1 ? Colors.green : Colors.grey),
                                  onPressed: () => _vote(post.reference, votes, 1),
                                ),
                                Text("$upvotes"),
                                const SizedBox(width: 16),
                                IconButton(
                                  icon: Icon(Icons.thumb_down,
                                      color: userVote == -1 ? Colors.red : Colors.grey),
                                  onPressed: () => _vote(post.reference, votes, -1),
                                ),
                                Text("$downvotes"),
                                const SizedBox(width: 16),
                                Text(
                                  "• ${_formatTime((data['timestamp'] as Timestamp).toDate())}",
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ],
                        ),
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

  String _formatTime(DateTime time) {
    final duration = DateTime.now().difference(time);
    if (duration.inMinutes < 60) return '${duration.inMinutes}m ago';
    if (duration.inHours < 24) return '${duration.inHours}h ago';
    return '${duration.inDays}d ago';
  }
}
