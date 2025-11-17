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
        'timestamp': DateTime.now().subtract(Duration(minutes: _rnd.nextInt(120))),
      });
    }
  }

  Future<void> _addAIQuestion() async {
    try {
      final question = await _aiService.generateQuestion(
        "Generate a short, interesting sports-related question for a social media feed."
      );
      setState(() {
        _feed.insert(0, {
          'user': 'AI',
          'post': question,
          'upvotes': 0,
          'downvotes': 0,
          'timestamp': DateTime.now(),
        });
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating AI question: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _addAIQuestion,
            child: const Text("Ask AI for a question"),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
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
                      Text(
                        "${post['upvotes']} 👍  •  ${post['downvotes']} 👎  •  ${_formatTime(post['timestamp'])}",
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    final duration = DateTime.now().difference(time);
    if (duration.inMinutes < 60) return '${duration.inMinutes}m ago';
    if (duration.inHours < 24) return '${duration.inHours}h ago';
    return '${duration.inDays}d ago';
  }
}
