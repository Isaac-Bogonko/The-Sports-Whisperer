import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/ai_service.dart';
import 'homepage.dart';

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final TextEditingController _postCtrl = TextEditingController();
  final AIService _ai = AIService();

  bool attachAI = false;
  bool loadingAI = false;
  String? aiResponse;

  String username = '';
  String? userId;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    userId = user.uid;
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists) {
        setState(() {
          username = doc.data()?['username'] ?? user.email ?? 'Anonymous';
        });
      } else {
        setState(() {
          username = user.email ?? 'Anonymous';
        });
      }
    } catch (e) {
      setState(() {
        username = user.email ?? 'Anonymous';
      });
      print("Error loading user info: $e");
    }
  }

  Future<void> _generateAIResponse() async {
    if (_postCtrl.text.trim().isEmpty) return;

    setState(() => loadingAI = true);
    try {
      final res = await _ai.askAI(
        "Provide a helpful sports-related opinion or analysis based on: ${_postCtrl.text}"
      );
      setState(() => aiResponse = res);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("AI Error: $e")),
      );
    }
    setState(() => loadingAI = false);
  }

  Future<void> _submitPost() async {
    final text = _postCtrl.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Write something first")));
      return;
    }

    if (attachAI && loadingAI) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Wait for AI response to finish")));
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('posts').add({
        'user': username,
        'userId': userId,
        'post': text,
        'ai': aiResponse,
        'timestamp': DateTime.now(),
        'upvotes': 0,
        'downvotes': 0,
      });

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error posting: $e")));
    }
  }

  @override
  void dispose() {
    _postCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Post")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _postCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "What’s on your mind?",
              ),
            ),

            Row(
              children: [
                Checkbox(
                  value: attachAI,
                  onChanged: (val) {
                    setState(() {
                      attachAI = val!;
                    });
                    if (val == true) {
                      _generateAIResponse();
                    } else {
                      setState(() => aiResponse = null);
                    }
                  },
                ),
                const Text("Attach AI Response"),
              ],
            ),

            if (attachAI)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: loadingAI
                    ? const Text("AI is thinking...")
                    : Text(aiResponse ?? "AI will respond soon"),
              ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: loadingAI ? null : _submitPost,
              child: const Text("Post"),
            ),
          ],
        ),
      ),
    );
  }
}
