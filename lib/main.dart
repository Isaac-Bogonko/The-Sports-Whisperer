import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

// Keep all relevant screens
import 'screens/feed_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';

// Keep firebase options if teammate uses it
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Keep teammate's Firebase initialization
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sports Whisperer',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: FeedScreen(), // Or login screen if you prefer
    );
  }
}
