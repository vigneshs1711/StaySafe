import 'package:flutter/material.dart';

import 'splash_page.dart'; // 👈 your stock page file

void main() {
  runApp(const SafeStayApp());
}

class SafeStayApp extends StatelessWidget {
  const SafeStayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SafeStay',

      theme: ThemeData(
        primaryColor: Colors.black,
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Poppins', // optional (if you added font)
      ),

      /// 🏠 START SCREEN
      home: const SplashPage(),
    );
  }
}
