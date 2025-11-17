import 'package:flutter/material.dart';
import '../services/ai_service.dart';

class ForYouPage extends StatefulWidget {
  const ForYouPage({super.key});

  @override
  State<ForYouPage> createState() => _ForYouPageState();
}

class _ForYouPageState extends State<ForYouPage> {
  final TextEditingController _questionController = TextEditingController();
  String _aiResponse = "Ask a sports question and the AI’s answer will appear here.";
  String? _lastQuestion;

  void _onAskPressed() async {
  final question = _questionController.text.trim();

  if (question.isEmpty) {
    setState(() => _aiResponse = "Please type a question first.");
    return;
  }

  setState(() {
    _aiResponse = "Thinking...";
    _lastQuestion = question;
  });

  try {
    final aiService = AIService();
    final answer = await aiService.askAI(question);

    setState(() {
      _aiResponse = answer;
    });
  } catch (e) {
    setState(() {
      _aiResponse = "Error contacting AI: $e";
    });
  }
}


  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Ask the Sports Whisperer", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _questionController,
            maxLines: 2,
            decoration: const InputDecoration(
              hintText: "Example: Who is more clutch, Player A or Player B?",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(onPressed: _onAskPressed, child: const Text("Ask AI")),
          ),
          const SizedBox(height: 16),
          const Text("AI Response:", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey),
              ),
              child: SingleChildScrollView(
                child: Text(_lastQuestion == null ? _aiResponse : "Q: $_lastQuestion\n\n$_aiResponse"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
