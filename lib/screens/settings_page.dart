import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final User? user = FirebaseAuth.instance.currentUser;
  String username = '';
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user!.uid).get();
        if (doc.exists) {
          setState(() {
            username = doc.data()?['username'] ?? '';
            loading = false;
          });
        } else {
          setState(() => loading = false);
        }
      } catch (e) {
        print("Error loading user info: $e");
        setState(() => loading = false);
      }
    }
  }

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    // After logout, navigate to login screen
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/login');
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
            "Profile & Settings",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          loading
              ? const Center(child: CircularProgressIndicator())
              : ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(username.isNotEmpty ? username : "No username"),
                  subtitle: Text(user?.email ?? "No email"),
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
              onPressed: _logout,
              child: const Text("Log out"),
            ),
          ),
        ],
      ),
    );
  }
}
