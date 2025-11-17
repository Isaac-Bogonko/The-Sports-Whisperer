import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final TextEditingController _postController = TextEditingController();
  final AIService _aiService = AIService();
  final AuthService _auth = AuthService();

  bool _loading = false;
  bool _attachAI = false; // Toggle for AI response

  void _submitPost() async {
    final postText = _postController.text.trim();
    if (postText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please type a post.')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      String? aiResponse;
      if (_attachAI) {
        aiResponse = await _aiService.generateQuestion(
          "Generate a short, relevant AI response for this post: \"$postText\""
        );
      }

      final user = _auth.currentUser;
      if (user == null) throw Exception("No logged-in user.");

      // Save to Firestore
      await FirebaseFirestore.instance.collection('posts').add({
        'userId': user.uid,
        'email': user.email,
        'content': postText,
        'aiResponse': aiResponse,
        'timestamp': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Post submitted!')),
      );
      _postController.clear();
      setState(() => _attachAI = false);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  void _askAI() async {
    if (_postController.text.trim().isEmpty) return;

    setState(() => _loading = true);
    try {
      final aiText = await _aiService.generateQuestion(
        "Generate a short, relevant AI response for this post: \"${_postController.text}\""
      );
      setState(() => _postController.text += "\n\nAI: $aiText");
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error generating AI response: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Create a Post",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _postController,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: "What's on your mind?",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Checkbox(
                value: _attachAI,
                onChanged: (val) {
                  setState(() => _attachAI = val ?? false);
                },
              ),
              const Text("Attach AI response"),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _loading ? null : _submitPost,
                  child: _loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text("Post"),
                ),
              ),
              const SizedBox(width: 12),
              if (_attachAI)
                Expanded(
                  child: ElevatedButton(
                    onPressed: _loading ? null : _askAI,
                    child: const Text("Preview AI"),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
