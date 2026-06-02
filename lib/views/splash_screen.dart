// lib/views/splash_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdam_app/constants/app_routes.dart';
import 'package:pdam_app/constants/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _fillController;
  late AnimationController _logoController;
  late Animation<double> _fillAnimation;
  late Animation<double> _logoFadeAnimation;
  late Animation<double> _logoScaleAnimation;

  @override
  void initState() {
    super.initState();

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _fillController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _fillAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fillController, curve: Curves.easeInOut),
    );

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _logoFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeIn),
    );
    _logoScaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );

    _startAnimation();
  }

  void _startAnimation() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 600));
    _fillController.forward();
    await Future.delayed(const Duration(milliseconds: 2600));
    _navigateToNext();
  }

  void _navigateToNext() {
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void dispose() {
    _waveController.dispose();
    _fillController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: AnimatedBuilder(
        animation: Listenable.merge([_waveController, _fillAnimation]),
        builder: (context, child) {
          return Stack(
            children: [
              // Wave fill from bottom
              Positioned.fill(
                child: ClipPath(
                  clipper: WaveClipper(
                    fillLevel: _fillAnimation.value,
                    wavePhase: _waveController.value,
                  ),
                  child: Container(color: AppColors.primary),
                ),
              ),

              // Logo center
              Center(
                child: AnimatedBuilder(
                  animation: _logoController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _logoFadeAnimation.value,
                      child: Transform.scale(
                        scale: _logoScaleAnimation.value,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Logo PDAM
                            Image.asset(
                              'assets/logo_pdam.png',
                              width: 100,
                              height: 100,
                              errorBuilder: (_, __, ___) => Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.15),
                                ),
                                child: const Icon(
                                  Icons.water_drop,
                                  size: 56,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'PDAM Mobile',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: _fillAnimation.value > 0.5
                                    ? Colors.white
                                    : AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class WaveClipper extends CustomClipper<Path> {
  final double fillLevel;
  final double wavePhase;

  WaveClipper({required this.fillLevel, required this.wavePhase});

  @override
  Path getClip(Size size) {
    final path = Path();
    const waveHeight = 30.0;
    final baseY = size.height * (1.0 - fillLevel);

    path.moveTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, baseY);

    for (double x = size.width; x >= 0; x -= 1) {
      final y = baseY +
          sin((x / size.width * 2 * pi) + (wavePhase * 2 * pi)) * waveHeight;
      path.lineTo(x, y);
    }

    path.lineTo(0, baseY);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(WaveClipper oldClipper) =>
      oldClipper.fillLevel != fillLevel || oldClipper.wavePhase != wavePhase;
}