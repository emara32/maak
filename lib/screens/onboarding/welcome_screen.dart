import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../widgets/widgets.dart';

/// 02 - Welcome
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Stack(
          children: [
            Decor(
              'welcome_hills',
              width: size.width,
              height: 170,
              left: 0,
              bottom: 0,
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 42, 24, 150),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AspectRatio(
                      aspectRatio: 400 / 340,
                      child: Art(
                        'welcome',
                        label: 'Four smiling friends on a road, one of them '
                            'in a wheelchair and one with a white cane',
                      ),
                    ),
                    const SizedBox(height: 36),
                    Text(
                      "Welcome to MA'AK",
                      textAlign: TextAlign.center,
                      style: AppText.bold(32),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 310),
                        child: Text(
                          'Your journey, your way. Accessible rides for '
                          'everyone.',
                          textAlign: TextAlign.center,
                          style: AppText.regular(16, height: 1.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    AppButton(
                      'Get Started',
                      onTap: () => go(context, Routes.role),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
