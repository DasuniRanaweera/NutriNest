
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Open the onboarding screen after 3 seconds
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const OnboardingScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.warmCream,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Image.asset(
                'assets/images/NutriNest Healthy Living Logo.png',
                width: 250,
                height: 165,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Text(
                    'NutriNest logo could not be loaded',
                    style: TextStyle(color: Colors.red),
                  );
                },
              ),

              const SizedBox(height: 25),

              const Text(
                'Your Smart Meal Planning Companion',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.deepForest,
                ),
              ),

              const SizedBox(height: 55),

              const SizedBox(
                width: 25,
                height: 25,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppTheme.botanicalGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
