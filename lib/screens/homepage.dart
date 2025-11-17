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
class ForYouPage extends StatelessWidget {
  const ForYouPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Demo feed data – these are just fake accounts & posts
    final posts = [
      {
        "name": "ClutchTalk",
        "handle": "@clutchtalk23",
        "time": "2h ago",
        "content":
            "Hot take: The Kings are one elite defender away from being a real contender.",
        "likes": 124
      },
      {
        "name": "HoopsNerd",
        "handle": "@hoopsnerd",
        "time": "3h ago",
        "content":
            "Is Player X actually overrated or just used wrong in that system?",
        "likes": 89
      },
      {
        "name": "GridironGuru",
        "handle": "@gridironguru",
        "time": "5h ago",
        "content":
            "If Team B loses this week, do they blow it up or run it back one more year?",
        "likes": 47
      },
      {
        "name": "StatsOverHype",
        "handle": "@statsoverhype",
        "time": "1d ago",
        "content":
            "Advanced stats say Player Y is top 5 at his position, but nobody talks about him.",
        "likes": 203
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User row
                Row(
                  children: [
                    const CircleAvatar(
                      child: Icon(Icons.person),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post["name"] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "${post["handle"]} • ${post["time"]}",
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Post content
                Text(
                  post["content"] as String,
                  style: const TextStyle(fontSize: 15),
                ),
                const SizedBox(height: 8),

                // Actions row
                Row(
                  children: [
                    Icon(Icons.favorite_border, size: 18, color: Colors.grey[700]),
                    const SizedBox(width: 4),
                    Text(
                      "${post["likes"]} likes",
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.mode_comment_outlined,
                        size: 18, color: Colors.grey[700]),
                    const SizedBox(width: 16),
                    Icon(Icons.share_outlined,
                        size: 18, color: Colors.grey[700]),
                  ],
                ),
              ],
            ),
          ),
        );
      },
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
class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final TextEditingController _questionController = TextEditingController();

  String _aiResponse =
      "Ask a sports question here and a demo AI response will appear below.";
  String? _lastQuestion;

  void _onAskAI() {
    final question = _questionController.text.trim();

    setState(() {
      if (question.isEmpty) {
        _aiResponse = "Please type a question before asking the AI.";
        _lastQuestion = null;
      } else {
        _lastQuestion = question;
        _aiResponse =
            "Demo AI response for:\n\n\"$question\"\n\n"
            "(In the real app, this would be replaced by an actual AI-generated answer.)";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Create a Post / Ask the AI",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "Write a sports question or hot take. You can also send it to the AI "
            "to get a suggested answer or analysis.",
          ),
          const SizedBox(height: 16),

          // Question input
          TextField(
            controller: _questionController,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: "Example: Who is more clutch, Player A or Player B?",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),

          // Buttons row
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _onAskAI,
                  icon: const Icon(Icons.smart_toy),
                  label: const Text("Ask AI"),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: null, // later: backend teammate can hook this up
                  icon: const Icon(Icons.send),
                  label: const Text("Post (demo)"),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          const Text(
            "AI Suggested Response:",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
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
