import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/player_background.dart';
import 'main_player_screen.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> with TickerProviderStateMixin {
  late AnimationController _mainController;

  // Text animations
  late Animation<double> _revealAnimation1;
  late Animation<double> _flashAnimation1;

  late Animation<double> _revealAnimation2;
  late Animation<double> _flashAnimation2;

  late Animation<double> _revealAnimation3;
  late Animation<double> _flashAnimation3;

  // ✅ Logo animations
  late Animation<double> _logoFade;
  late Animation<double> _logoScale;

  bool _showProgressBar = false;
  double _progressValue = 0.0;
  Timer? _progressTimer;

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );

    // Line 1
    _revealAnimation1 = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.0, 0.25, curve: Curves.easeInOut),
    );

    _flashAnimation1 = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.3, curve: Curves.linear),
      ),
    );

    // Line 2
    _revealAnimation2 = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.25, 0.5, curve: Curves.easeInOut),
    );

    _flashAnimation2 = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.25, 0.55, curve: Curves.linear),
      ),
    );

    // Line 3
    _revealAnimation3 = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.5, 0.75, curve: Curves.easeInOut),
    );

    _flashAnimation3 = Tween<double>(begin: -1.0, end: 2.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.5, 0.8, curve: Curves.linear),
      ),
    );

    // ✅ Logo animation (after text)
    _logoFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.75, 1.0, curve: Curves.easeIn),
    );

    _logoScale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.75, 1.0, curve: Curves.easeOutBack),
      ),
    );

    _mainController.forward().then((_) {
      if (mounted) {
        setState(() {
          _showProgressBar = true;
        });
        _startLoading();
      }
    });
  }

  void _startLoading() {
    _progressTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (mounted) {
        setState(() {
          if (_progressValue < 1.0) {
            _progressValue += 0.02;
          } else {
            _progressTimer?.cancel();
            _navigateToMain();
          }
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _navigateToMain() {
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
          const MainPlayerScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOutCubic;

            var tween =
            Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            var offsetAnimation = animation.drive(tween);

            return SlideTransition(position: offsetAnimation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 1000),
        ),
      );
    }
  }

  @override
  void dispose() {
    _mainController.dispose();
    _progressTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const PlayerBackground(),
          SafeArea(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),

                  _buildAnimatedText(
                    text: AppStrings.landingLine1,
                    style: GoogleFonts.cinzel(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.gold,
                      letterSpacing: 2.0,
                    ),
                    revealAnimation: _revealAnimation1,
                    flashAnimation: _flashAnimation1,
                    showGlow: true,
                  ),

                  const SizedBox(height: 16),

                  _buildAnimatedText(
                    text: AppStrings.landingLine2,
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                    revealAnimation: _revealAnimation2,
                    flashAnimation: _flashAnimation2,
                    showGlow: false,
                  ),

                  const SizedBox(height: 24),

                  _buildAnimatedText(
                    text: AppStrings.landingLine3,
                    style: GoogleFonts.cinzel(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 4.0,
                    ),
                    revealAnimation: _revealAnimation3,
                    flashAnimation: _flashAnimation3,
                    showGlow: true,
                  ),

                  const SizedBox(height: 30),

                  // ✅ Logo appears here
                  _buildLogo(),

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

  Widget _buildAnimatedText({
    required String text,
    required TextStyle style,
    required Animation<double> revealAnimation,
    required Animation<double> flashAnimation,
    required bool showGlow,
  }) {
    return AnimatedBuilder(
      animation: Listenable.merge([revealAnimation, flashAnimation]),
      builder: (context, child) {
        return ClipRect(
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: revealAnimation.value,
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) {
                return LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  stops: [
                    flashAnimation.value - 0.2,
                    flashAnimation.value,
                    flashAnimation.value + 0.2,
                  ],
                  colors: [
                    style.color!,
                    Colors.white.withOpacity(0.95),
                    style.color!,
                  ],
                ).createShader(bounds);
              },
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: style.copyWith(
                  shadows: [
                    if (showGlow)
                      Shadow(
                        blurRadius: 15.0,
                        color: Colors.white.withOpacity(0.3),
                      ),
                    Shadow(
                      blurRadius: 10.0,
                      color: Colors.black.withOpacity(0.5),
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ✅ LOGO WIDGET
  Widget _buildLogo() {
    return AnimatedBuilder(
      animation: Listenable.merge([_logoFade, _logoScale]),
      builder: (context, child) {
        return Opacity(
          opacity: _logoFade.value,
          child: Transform.translate(
            offset: Offset(0, (1 - _logoFade.value) * 20),
            child: Transform.scale(
              scale: _logoScale.value,
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/repentance_and_holiness.png',
                    height: 80,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "REPENTANCE & HOLINESS",
                    style: GoogleFonts.cinzel(
                      color: AppColors.gold,
                      fontSize: 14,
                      letterSpacing: 3,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
          Text(
            AppStrings.heIsComing,
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 12,
              letterSpacing: 4,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}