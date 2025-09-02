import 'package:flutter/material.dart';
import 'screens/home.dart';
import 'screens/chat.dart';
import 'screens/profile.dart';
import 'screens/scan.dart';
import 'screens/trends.dart';

import 'package:flutter_gemini/flutter_gemini.dart';
import 'secret_key/openAiApi.dart'; // Import your key.dart file
import 'package:hive_flutter/hive_flutter.dart'; //initializing hive

Future<void> main() async {
  await Hive.initFlutter();
  Gemini.init(apiKey: apikey1); // Use the constant from key.dart
  runApp(HealthMateApp());
}

class HealthMateApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HealthMate AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.teal),
      initialRoute: '/home',
      routes: {
        '/home': (ctx) => HomeScreen(),
        '/chat': (ctx) => ChatScreen(),
        '/profile': (ctx) => ProfileScreen(),
        '/scan': (ctx) => ScanScreen(),
        '/trends': (ctx) => TrendsScreen(),
      },
    );
  }
}
