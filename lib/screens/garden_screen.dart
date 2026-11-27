import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/lenis_scroll.dart';
import '../widgets/motion.dart';
import '../widgets/plant.dart';
import '../widgets/scroll_reveal_title.dart';

class GardenScreen extends StatelessWidget {
  const GardenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final next = s.leavesToNext;
    return SoftBackground(
      colors: const [Color(0xFFBFE3F2), Color(0xFFE6F3D2), Color(0xFFD5EBB5)],
      child: SafeArea(
        bottom: false,
        child: LenisScroll(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.eco_rounded, color: AppColors.leaf),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Your Garden',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.ink)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                        color: Colors.white70, borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      children: [
                        const Icon(Icons.eco_rounded, color: AppColors.leaf, size: 18),
                        const SizedBox(width: 6),
                        Text('${s.leaves}', style: const TextStyle(fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Appear(
                child: SizedBox(
                  height: 340,
                  child: Stack(
                    alignment: Alignment.bottomCenter,
                    children: [
                      const Positioned(left: -20, right: -20, bottom: 0, child: Hills(height: 150)),
                      Positioned(
                          bottom: 20, child: PlantView(stage: s.plantStage, size: 300)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ScrollRevealTitle('Your plant is ${s.stageName}'),
              const SizedBox(height: 14),
              Appear(
                delay: const Duration(milliseconds: 200),
                child: HoverScale(
                  child: SoftCard(
                    radius: 22,
                    child: Row(
                      children: [
                        const IconBadge(icon: Icons.eco_rounded, color: AppColors.leaf, size: 52),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Keep going!',
                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 2),
                              Text(
                                next == null
                                    ? 'Your plant is fully bloomed. Amazing!'
                                    : 'Complete $next more habits to help your plant grow bigger!',
                                style: const TextStyle(fontSize: 13, color: Colors.black54),
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: s.stageProgress),
                                  duration: const Duration(milliseconds: 900),
                                  builder: (_, v, __) => LinearProgressIndicator(
                                      value: v,
                                      minHeight: 8,
                                      color: AppColors.forest,
                                      backgroundColor: AppColors.mint),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const ScrollRevealTitle('Growth Stages'),
              const SizedBox(height: 12),
              for (var i = 0; i < AppState.stageNames.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Appear(
                    delay: Duration(milliseconds: 70 * i),
                    child: HoverScale(
                      scale: 1.02,
                      child: SoftCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        radius: 16,
                        child: Row(
                          children: [
                            PlantView(stage: i, size: 56, showPot: false),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(AppState.stageNames[i],
                                      style: const TextStyle(fontWeight: FontWeight.w800)),
                                  Text('${AppState.stageLeaves[i]}+ leaves',
                                      style: const TextStyle(fontSize: 12, color: Colors.black54)),
                                ],
                              ),
                            ),
                            Icon(
                              s.plantStage >= i ? Icons.check_circle_rounded : Icons.lock_outline_rounded,
                              color: s.plantStage >= i ? AppColors.forest : Colors.black26,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 90),
            ],
          ),
        ),
      ),
    );
  }
}
