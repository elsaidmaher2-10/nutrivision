import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../app/router/route_names.dart';
import '../../../../../core/constants/app_colors.dart';
import '../widgets/splash_logo_section.dart';
import '../widgets/splash_background_decor.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(
      begin: 0.95,
      end: 1.05,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(milliseconds: 2400));

    if (!mounted) return;

    var onboardingCompleted = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;
    } catch (_) {
      onboardingCompleted = false;
    }

    try {
      final user = await FirebaseAuth.instance.authStateChanges().first;
      if (!mounted) return;

      if (user != null) {
        context.go(RouteNames.home);
      } else if (onboardingCompleted) {
        context.go(RouteNames.welcome);
      } else {
        context.go(RouteNames.onboarding);
      }
    } catch (_) {
      if (mounted) {
        context.go(
          onboardingCompleted ? RouteNames.welcome : RouteNames.onboarding,
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          const SplashBackgroundDecor(),
          Center(child: SplashLogoSection(scaleAnimation: _scaleAnimation)),
        ],
      ),
    );
  }
}
