import 'package:delivery_person_app/logic/api_services/shared_preference.dart';
import 'package:delivery_person_app/screens/auth/sign_in.dart';
import 'package:delivery_person_app/screens/bottomNavigation/bottom_navigation_bar.dart';
import 'package:delivery_person_app/screens/home/homeoldscreen.dart';
import 'package:delivery_person_app/screens/home/popup/popup_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/preference_manager.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkToken();
  }

  Future<void> _checkToken() async {
    // Initialize PreferenceManager
    await PreferenceManager.init();

    // Wait for 2 seconds to show the splash screen
    await Future.delayed(const Duration(seconds: 2));

    // Get token using PreferenceManager
    final token = PreferenceManager.getStringValue(key: 'token');
    print("============>");
    print(token);

    // Navigate based on token existence
    if (mounted) {
      if (token != null && token.isNotEmpty) {
        Navigator.pushReplacement(
          context,
          // MaterialPageRoute(builder: (context) => DriverNoticePopup(token: token)),
          MaterialPageRoute(builder: (context) => Bottombar(loadId: "")),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SignIn()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FlutterLogo(size: 100), // Replace with your app logo
            SizedBox(height: 20),
            Text(
              'Say DeliveRO',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}