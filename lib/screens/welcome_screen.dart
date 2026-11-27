import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import '../widgets/plant.dart';

/// Halaman 1: Welcome / onboarding.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    return Scaffold(
      body: SoftBackground(
        child: Stack(
          children: [
            const Positioned(left: 0, right: 0, bottom: 0, child: Hills(height: 260)),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    const Spacer(flex: 2),
                    const Appear(child: Icon(Icons.eco_rounded, size: 56, color: AppColors.leaf)),
                    const SizedBox(height: 6),
                    const Appear(
                      delay: Duration(milliseconds: 150),
                      child: Text('HabitGarden',
                          style: TextStyle(
                              fontSize: 40, fontWeight: FontWeight.w900, color: AppColors.forest)),
                    ),
                    const SizedBox(height: 8),
                    const Appear(
                      delay: Duration(milliseconds: 300),
                      child: Text('Grow Better Habits,\nGrow a Happier You',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16, height: 1.4, color: AppColors.ink)),
                    ),
                    const Spacer(),
                    const Appear(
                      delay: Duration(milliseconds: 450),
                      child: PlantView(stage: 1, size: 240),
                    ),
                    const Spacer(flex: 2),
                    Appear(
                      delay: const Duration(milliseconds: 600),
                      child: HoverScale(
                        child: FilledButton(
                            onPressed: s.completeOnboarding, child: const Text('Get Started')),
                      ),
                    ),
                    TextButton(
                      onPressed: s.completeOnboarding,
                      child: const Text('Masuk',
                          style: TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 12),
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
