import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/widgets.dart';

/// 01 - Splash
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2400), _continue);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _continue() {
    if (_left || !mounted) return;
    _left = true;
    swap(context, Routes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    const dots = [AppColors.mint, AppColors.onDark, AppColors.gold];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.deepTeal,
        body: Semantics(
          button: true,
          label: tr('Continue to welcome'),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _continue,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/splash.jpg',
                    fit: BoxFit.cover,
                    semanticLabel: "MA'AK, معاك",
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 96,
                  child: Looping(
                    duration: const Duration(milliseconds: 1400),
                    builder: (context, progress) => Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < dots.length; i++)
                          _dot(dots[i], (progress - i * 0.15) % 1),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _dot(Color color, double phase) {
    final lift = phase < 0.4 ? 1 - (phase - 0.2).abs() / 0.2 : 0.0;
    return Container(
      width: 7,
      height: 7,
      margin: const EdgeInsets.symmetric(horizontal: 4.5),
      decoration: BoxDecoration(
        color: color.withAlpha((90 + 165 * lift).round()),
        shape: BoxShape.circle,
      ),
    );
  }
}
