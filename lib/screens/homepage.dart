import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Import pages
import 'feed_page.dart';
import 'ask_ai_page.dart';
import 'create_post_page.dart';
import 'notifications_page.dart';
import 'settings_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  // 🔥 ADD THIS — get current user email
  final User? user = FirebaseAuth.instance.currentUser;

  int _currentIndex = 0;

  final List<Widget> _pages = [
    const FeedPage(),        // Real feed
    const ForYouPage(),      // AI moved here
    const CreatePostPage(),  
    const NotificationsPage(),
    const SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // 👇 Show the logged-in email at the top
        title: Text(
          user != null ? "Welcome, ${user!.email}" : "The Sports Whisperer",
        ),
      ),
      body: _pages[_currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'For You'),
          BottomNavigationBarItem(icon: Icon(Icons.psychology), label: 'Ask AI'),
          BottomNavigationBarItem(icon: Icon(Icons.add_box), label: 'Create'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Alerts'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}
