import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import 'dart:math';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  final AIService _aiService = AIService();
  final Random _rnd = Random();

  final List<Map<String, dynamic>> _feed = [];
  final List<String> _fakeUsers = ['Alice', 'Bob', 'Charlie', 'Dana', 'Eli', 'Fiona'];

  final TextEditingController _postCtrl = TextEditingController();
  bool _attachAI = false;
  String _aiText = "";
  bool _posting = false;

  @override
  void initState() {
    super.initState();
    _generateFakeFeed(10);
  }

  void _generateFakeFeed(int count) {
    final fakePosts = [
      'Who do you think will win tonight’s game?',
      'Player X is playing amazing this season!',
      'Is Team Y overrated?',
      'Should Team Z rebuild or go all-in?',
      'Best rookie of the season so far?',
      'Top 3 clutch moments this week?',
    ];
    for (int i = 0; i < count; i++) {
      _feed.add({
        'user': _fakeUsers[_rnd.nextInt(_fakeUsers.length)],
        'post': fakePosts[_rnd.nextInt(fakePosts.length)],
        'upvotes': _rnd.nextInt(100),
        'downvotes': _rnd.nextInt(50),
        'userUpvoted': false,
        'userDownvoted': false,
        'timestamp': DateTime.now().subtract(Duration(minutes: _rnd.nextInt(120))),
      });
    }
  }

  Future<void> _attachAIResponse() async {
    if (_postCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please type a post first.")),
      );
      return;
    }

    setState(() => _posting = true);

    try {
      final aiResponse = await _aiService.askAI(
          "Generate a short, interesting AI response for this post: ${_postCtrl.text.trim()}");
      setState(() {
        _aiText = aiResponse;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating AI response: $e')),
      );
    } finally {
      setState(() => _posting = false);
    }
  }

  void _submitPost() {
    if (_postCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please type a post first.")),
      );
      return;
    }

    setState(() {
      _feed.insert(0, {
        'user': 'You',
        'post': _attachAI && _aiText.isNotEmpty
            ? "${_postCtrl.text.trim()}\n\nAI: $_aiText"
            : _postCtrl.text.trim(),
        'upvotes': 0,
        'downvotes': 0,
        'userUpvoted': false,
        'userDownvoted': false,
        'timestamp': DateTime.now(),
      });
      _postCtrl.clear();
      _aiText = "";
      _attachAI = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // New Post Section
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
                  setState(() {
                    _attachAI = val ?? false;
                  });
                  if (_attachAI) {
                    await _attachAIResponse();
                  } else {
                    setState(() {
                      _aiText = "";
                    });
                  }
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
            child: ListView.builder(
              itemCount: _feed.length,
              itemBuilder: (context, index) {
                final post = _feed[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(child: Text(post['user'][0])),
                    title: Text(post['user']),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(post['post']),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            // Upvote
                            IconButton(
                              icon: Icon(Icons.thumb_up,
                                  color: post['userUpvoted'] ? Colors.green : Colors.grey),
                              onPressed: () {
                                setState(() {
                                  if (post['userUpvoted']) {
                                    post['upvotes']--;
                                    post['userUpvoted'] = false;
                                  } else {
                                    post['upvotes']++;
                                    post['userUpvoted'] = true;
                                    if (post['userDownvoted']) {
                                      post['downvotes']--;
                                      post['userDownvoted'] = false;
                                    }
                                  }
                                });
                              },
                            ),
                            Text("${post['upvotes']}"),
                            const SizedBox(width: 16),
                            // Downvote
                            IconButton(
                              icon: Icon(Icons.thumb_down,
                                  color: post['userDownvoted'] ? Colors.red : Colors.grey),
                              onPressed: () {
                                setState(() {
                                  if (post['userDownvoted']) {
                                    post['downvotes']--;
                                    post['userDownvoted'] = false;
                                  } else {
                                    post['downvotes']++;
                                    post['userDownvoted'] = true;
                                    if (post['userUpvoted']) {
                                      post['upvotes']--;
                                      post['userUpvoted'] = false;
                                    }
                                  }
                                });
                              },
                            ),
                            Text("${post['downvotes']}"),
                            const SizedBox(width: 16),
                            Text(
                              "• ${_formatTime(post['timestamp'])}",
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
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
