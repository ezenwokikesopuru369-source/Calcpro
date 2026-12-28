
import 'package:flutter/material.dart';

void main() {
  runApp(const CalcProApp());
}

class CalcProApp extends StatelessWidget {
  const CalcProApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF080808),
        body: const Center(
          child: Text(
            'CalcPro is working!',
            style: TextStyle(
              color: Color(0xFFFF3B70),
              fontSize: 28,
            ),
          ),
        ),
      ),
    );
  }
}

                
