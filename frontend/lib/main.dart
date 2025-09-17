import 'package:flutter/material.dart';
import 'package:frontend/screens/home.dart';
import 'package:frontend/screens/decision.dart'; // <-- you'll create this next

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Decisio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),

      // Initial screen
      initialRoute: '/',

      // Routes map
      routes: {
        '/': (context) => const HomePage(),
        '/decision': (context) => const DecisionPage(), // <-- new screen
      },
    );
  }
}
