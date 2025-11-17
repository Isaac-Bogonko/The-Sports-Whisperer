import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const ForYouPage(),
    const TrendingPage(),
    const CreatePostPage(),
    const NotificationsPage(),
    const SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('The Sports Whisperer'),
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'For You'),
          BottomNavigationBarItem(icon: Icon(Icons.trending_up), label: 'Trending'),
          BottomNavigationBarItem(icon: Icon(Icons.add_box), label: 'Create Post'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notifications'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

// Placeholder pages
// Placeholder pages → REAL PAGES

// 1) For You = Ask AI homepage
class ForYouPage extends StatefulWidget {
  const ForYouPage({super.key});

  @override
  State<ForYouPage> createState() => _ForYouPageState();
}

class _ForYouPageState extends State<ForYouPage> {
  final TextEditingController _questionController = TextEditingController();

  String _aiResponse =
      "Ask a sports question and the AI’s answer will appear here.";
  String? _lastQuestion;

  void _onAskPressed() {
    final question = _questionController.text.trim();

    setState(() {
      if (question.isEmpty) {
        _aiResponse = "Please type a question first.";
        _lastQuestion = null;
      } else {
        _lastQuestion = question;
        _aiResponse =
            "Demo AI response for:\n\n\"$question\"\n\n(The real AI call will be wired up by the backend teammate.)";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Ask the Sports Whisperer",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "Type any sports-related question (strategy, stats, predictions, etc.) "
            "and send it to the AI.",
          ),
          const SizedBox(height: 16),

          // Question input
          TextField(
            controller: _questionController,
            maxLines: 2,
            decoration: const InputDecoration(
              hintText: "Example: Who is more clutch, Player A or Player B?",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          // Ask button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _onAskPressed,
              child: const Text("Ask AI"),
            ),
          ),
          const SizedBox(height: 16),

          const Text(
            "AI Response:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          // Response area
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
                child: Text(
                  _lastQuestion == null
                      ? _aiResponse
                      : "Q: $_lastQuestion\n\n$_aiResponse",
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 2) Trending page – simple static trending list for now
class TrendingPage extends StatelessWidget {
  const TrendingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final trendingTopics = [
      "Is Team A a real contender this season?",
      "Who wins MVP if the season ended today?",
      "Biggest surprise team of the year?",
      "Is Player X overrated or underrated?",
      "Should Team B rebuild or go all-in?"
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: trendingTopics.length,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.trending_up),
            title: Text(trendingTopics[index]),
            subtitle: const Text("Trending discussion topic"),
          ),
        );
      },
    );
  }
}

// 3) Create Post – simple stub where user would type a question/post
class CreatePostPage extends StatelessWidget {
  const CreatePostPage({super.key});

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
          const Text("Write a question or take to share with the community."),
          const SizedBox(height: 16),
          const TextField(
            maxLines: 5,
            decoration: InputDecoration(
              hintText: "What’s your hot take?",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: null, // will be wired to backend later
              child: const Text("Post (demo only)"),
            ),
          ),
        ],
      ),
    );
  }
}

// 4) Notifications – basic placeholder list
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final notifications = [
      "Your question got 3 new replies.",
      "AI answered your latest question.",
      "Player X is trending on your For You page.",
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: notifications.length,
      itemBuilder: (context, index) {
        return ListTile(
          leading: const Icon(Icons.notifications),
          title: Text(notifications[index]),
        );
      },
    );
  }
}

// 5) Settings / Profile – simple profile stub
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Profile & Settings",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const ListTile(
            leading: CircleAvatar(child: Icon(Icons.person)),
            title: Text("Demo User"),
            subtitle: Text("user@email.com"),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.lock),
            title: Text("Privacy & Security"),
          ),
          const ListTile(
            leading: Icon(Icons.notifications),
            title: Text("Notification Preferences"),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: null, // login teammate can hook logout here later
              child: const Text("Log out (demo)"),
            ),
          ),
        ],
      ),
    );
  }
}
