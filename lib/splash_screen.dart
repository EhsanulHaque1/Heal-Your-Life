import 'dart:async';
import 'package:flutter/material.dart';
import 'package:healyourlife/main.dart';
import 'package:healyourlife/user_setup_screen.dart';

class SplashScreen extends StatefulWidget {
  final bool isProfileSetupComplete;

  const SplashScreen({super.key, required this.isProfileSetupComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(
      const Duration(seconds: 3),
      () {
        if (widget.isProfileSetupComplete) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const UserSetupScreen()),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE0F2F1),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Image.asset('assets/images/hyl.png'),
              const SizedBox(height: 24),
              const Text(
                'ELEVATE YOUR LIFESTYLE WITH OUR MOBILE TECHNOLOGY',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
