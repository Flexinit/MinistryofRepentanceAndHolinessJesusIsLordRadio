import 'dart:async';
import 'package:flutter/material.dart';
import 'main_player_screen.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  bool _showProgressBar = false;
  double _progressValue = 0.0;
  Timer? _progressTimer;

  final int _totalDurationMs = 4000;
  final int _intervalMs = 50;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() => _showProgressBar = true);
        _startLoading();
      }
    });
  }

  void _startLoading() {
    int ticks = 0;
    int totalTicks = _totalDurationMs ~/ _intervalMs;

    _progressTimer =
        Timer.periodic(Duration(milliseconds: _intervalMs), (timer) {
          if (!mounted) {
            timer.cancel();
            return;
          }

          setState(() {
            ticks++;
            _progressValue = ticks / totalTicks;

            if (ticks >= totalTicks) {
              timer.cancel();
              _navigateToMain();
            }
          });
        });
  }

  void _navigateToMain() {
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const MainPlayerScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// 🎨 BACKGROUND (kept your original)
          Positioned.fill(
            child: Image.asset(
              'assets/images/background.png',
              fit: BoxFit.cover,
            ),
          ),

          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.7),
                    Colors.black.withOpacity(0.4),
                    Colors.black.withOpacity(0.8),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.2),
                  radius: 0.7,
                  colors: [
                    AppColors.gold.withOpacity(0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          /// 📱 CONTENT
          SafeArea(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),

                  /// TITLE
                  Text(
                    AppStrings.beHoly,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Arial',
                      fontWeight: FontWeight.bold,
                      fontSize: 32,
                      color: AppColors.white,
                      letterSpacing: 2.0,
                    ),
                  ),

                  Text(
                    AppStrings.landingLine1,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Arial',
                      fontWeight: FontWeight.bold,
                      fontSize: 32,
                      color: AppColors.gold,
                      letterSpacing: 2.0,
                    ),
                  ),


                  const SizedBox(height: 24),

                  /// SUBTITLE
                  Text(
                    AppStrings.landingLine2,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Arial',
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),

                  const SizedBox(height: 24),

                  /// THIRD LINE
                  Text(
                    AppStrings.landingLine3,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Arial',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                      letterSpacing: 4.0,
                    ),
                  ),

                  const SizedBox(height: 30),

                  /// LOGO
                  Column(
                    children: [
                      Image.asset(
                        'assets/images/repentance_and_holiness.png',
                        height: 80,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        "REPENTANCE & HOLINESS",
                        style: TextStyle(
                          fontFamily: 'Arial',
                          fontWeight: FontWeight.bold,
                          color: AppColors.gold,
                          fontSize: 14,
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  if (_showProgressBar) _buildProgressBar(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 60),
      child: Column(
        children: [
          SizedBox(
            width: 220,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: _progressValue,
                backgroundColor: Colors.white.withOpacity(0.1),
                valueColor:
                const AlwaysStoppedAnimation<Color>(AppColors.gold),
                minHeight: 4,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            AppStrings.heIsComing,
            style: TextStyle(
              fontFamily: 'Arial',
              fontWeight: FontWeight.bold,
              color: AppColors.gold,
              fontSize: 12,
              letterSpacing: 4,
            ),
          ),
        ],
      ),
    );
  }
}