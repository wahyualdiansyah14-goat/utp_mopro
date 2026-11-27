import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';
import '../widgets/plant.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

/// Halaman konfirmasi check-in setelah menyelesaikan habit.
class CheckInScreen extends StatelessWidget {
  const CheckInScreen({super.key, required this.habitTitle});
  final String habitTitle;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Check-in')),
      body: SoftBackground(
        child: Stack(
          children: [
            const Positioned(left: 0, right: 0, bottom: 0, child: Hills(height: 240)),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const Spacer(),
                    Appear(child: PlantView(stage: s.plantStage, size: 260)),
                    const SizedBox(height: 8),
                    const Appear(
                      delay: Duration(milliseconds: 200),
                      child: Text('Great Job!',
                          style: TextStyle(
                              fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.ink)),
                    ),
                    const SizedBox(height: 8),
                    Appear(
                      delay: const Duration(milliseconds: 320),
                      child: Text('You\'ve completed\n“$habitTitle” today!',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16, height: 1.4)),
                    ),
                    const SizedBox(height: 14),
                    Appear(
                      delay: const Duration(milliseconds: 440),
                      child: Chip(
                        avatar: const Icon(Icons.eco_rounded, color: AppColors.leaf, size: 18),
                        label: Text('+1 leaf  •  ${s.leaves} total',
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        backgroundColor: AppColors.mint,
                        side: BorderSide.none,
                      ),
                    ),
                    const Spacer(),
                    HoverScale(
                      child: FilledButton(
                          onPressed: () => Navigator.pop(context), child: const Text('Continue')),
                    ),
                    const SizedBox(height: 20),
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
