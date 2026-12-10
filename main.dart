import 'package:flutter/material.dart';
import 'screen/home.dart';

void main() {
  runApp(const PaintHouseWebApp());
}

class PaintHouseWebApp extends StatelessWidget {
  const PaintHouseWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Paint House',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const VerticalGameFrame(child: HomeScreen()),
    );
  }
}

class VerticalGameFrame extends StatelessWidget {
  final Widget child;
  const VerticalGameFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: Center(
        child: AspectRatio(
          aspectRatio: 9 / 16,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: child,
          ),
        ),
      ),
    );
  }
}
