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
      home: const HomeScreen(),
    );
  }
}
