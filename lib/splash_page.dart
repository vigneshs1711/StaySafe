import 'package:safestay/intro_page.dart';

import 'intro_page.dart';
import 'package:flutter/material.dart';
import 'dart:async';
// Change to your next page import

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  _SplashPageState createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    // Wait for 3 seconds and navigate to next screen
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => IntroPage(),
        ), // Change to your main page
      );
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromARGB(255, 17, 16, 16), // 0% Dark
              Color(0xFFFFFFFF), // 50% White
              Color.fromARGB(255, 39, 38, 38), // 100% Dark
            ],
          ),
        ),
        child: Center(
          child: Image.asset(
            'assets/Final_Logo.png',
            width: 200,
            height: 200,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
