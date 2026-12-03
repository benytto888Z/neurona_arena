import 'package:arcade_neurona_v2/core/utils/dimens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../../core/services/storage_service.dart';
import 'dashboard_screen.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final StorageService storage = Get.find<StorageService>();

  @override
  void initState() {
    super.initState();
    _navigateAfterSplash();
  }

  Future<void> _navigateAfterSplash() async {
    print('SplashScreen: waiting 4 seconds...');
    // Attendre 4 secondes
    await Future.delayed(const Duration(seconds: 8));

    if (!mounted) return;

    print('SplashScreen: navigation to ${storage.isLoggedIn ? 'Dashboard' : 'Login'}');

    // Déterminer la destination
    final nextScreen = storage.isLoggedIn
        ? const DashboardScreen()
        : const LoginScreen();

    // Transition personnalisée avec fade
    Get.to(
          () => nextScreen,
      transition: Transition.rightToLeftWithFade,
      duration: const Duration(milliseconds: 2500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Lottie animation - plein écran
          Container(
           // padding: EdgeInsets.only(right: 250.w),

            width: double.infinity,
            height: double.infinity,
             child:Lottie.asset(
              'assets/lottie/botneurona1.json',
              /*width: double.infinity,
              height: double.infinity,*/
              fit: BoxFit.contain,
              repeat: false,
            ),
          ),

          // Overlay semi-transparent
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  /*Colors.transparent,
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.7),*/
                  Colors.black.withOpacity(1),
                  Colors.black.withOpacity(0.7),
                  Colors.black.withOpacity(1),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),

          // Texte superposé
          Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const Spacer(),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 2000),
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 30 * (1 - value)),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  'NEURONA ARENA',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: Dimens.twentyFirstH * 2,
                    fontWeight: FontWeight.bold,

                    color: Colors.white,
                    letterSpacing: 3,
                    shadows: const [
                      Shadow(
                        color: Colors.black26,
                        blurRadius: 5,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 1000),
                curve: Curves.easeOut,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: child,
                  );
                },
                child: Text(
                  'Le Tournoi des Champions',
                  style: TextStyle(
                    fontSize: 18.sp,
                    color: Colors.white70,
                    letterSpacing: 1.5,
                    shadows: const [
                      Shadow(
                        color: Colors.black38,
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 60.h),
            ],
          ),
        ],
      ),
    );
  }
}