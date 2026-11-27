import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/lenis_scroll.dart';
import '../widgets/motion.dart';
import '../widgets/scroll_reveal_title.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  int _range = 0;
  static const _labels = ['7D', '30D', '1Y'];

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final rate = s.completion(_range);
    final change = s.change(_range);
    final bars = s.bars(_range);
    final labels = s.barLabels(_range);
    final up = change >= 0;
    final crowns = [const Color(0xFFF5B301), Colors.blueGrey, const Color(0xFFB87333)];

    return SoftBackground(
      child: SafeArea(
        bottom: false,
        child: LenisScroll(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.bar_chart_rounded, color: AppColors.forest, size: 28),
                  const SizedBox(width: 8),
                  const Expanded(child: ScrollRevealTitle('Statistics')),
                  const Icon(Icons.calendar_month_outlined),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  for (var i = 0; i < _labels.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: ChoiceChip(
                        label: Text(_labels[i]),
                        selected: _range == i,
                        showCheckmark: false,
                        selectedColor: AppColors.forest,
                        backgroundColor: Colors.white70,
                        labelStyle: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _range == i ? Colors.white : AppColors.ink),
                        onSelected: (_) => setState(() => _range = i),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Appear(
                child: HoverScale(
                  scale: 1.015,
                  child: SoftCard(
                    radius: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Habit Completion',
                                      style: TextStyle(fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  Text('${(rate * 100).round()}%',
                                      style: const TextStyle(
                                          fontSize: 40, fontWeight: FontWeight.w900)),
                                  Text(
                                    '${up ? '↑' : '↓'} ${up ? '+' : ''}${(change * 100).round()}%',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: up ? AppColors.forest : Colors.redAccent),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 84,
                              height: 84,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox.expand(
                                    child: TweenAnimationBuilder<double>(
                                      tween: Tween(begin: 0, end: rate),
                                      duration: const Duration(milliseconds: 900),
                                      curve: Curves.easeOutCubic,
                                      builder: (_, v, __) => CircularProgressIndicator(
                                        value: v,
                                        strokeWidth: 9,
                                        strokeCap: StrokeCap.round,
                                        color: AppColors.forest,
                                        backgroundColor: AppColors.mint,
                                      ),
                                    ),
                                  ),
                                  const Icon(Icons.eco_rounded, color: AppColors.leaf, size: 30),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 130,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (var i = 0; i < bars.length; i++)
                                Expanded(
                                  child: Column(
                                    children: [
                                      Expanded(
                                        child: Align(
                                          alignment: Alignment.bottomCenter,
                                          child: TweenAnimationBuilder<double>(
                                            key: ValueKey('$_range-$i'),
                                            tween: Tween(begin: 0, end: bars[i].clamp(0.05, 1.0)),
                                            duration: Duration(milliseconds: 600 + i * 60),
                                            curve: Curves.easeOutCubic,
                                            builder: (_, v, __) => FractionallySizedBox(
                                              heightFactor: v,
                                              child: Container(
                                                width: _range == 0 ? 20 : 14,
                                                decoration: BoxDecoration(
                                                  borderRadius: BorderRadius.circular(8),
                                                  color: AppColors.leaf
                                                      .withOpacity(0.45 + 0.55 * bars[i]),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(labels[i],
                                          style: const TextStyle(fontSize: 10, color: Colors.black54)),
                                    ],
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
              const ScrollRevealTitle('Top Habits'),
              const SizedBox(height: 12),
              for (var i = 0; i < s.topHabits.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Appear(
                    delay: Duration(milliseconds: 90 * i),
                    child: HoverScale(
                      scale: 1.02,
                      child: SoftCard(
                        padding: const EdgeInsets.all(12),
                        radius: 16,
                        child: Row(
                          children: [
                            IconBadge(
                                icon: s.topHabits[i].style.icon,
                                color: s.topHabits[i].style.color),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(s.topHabits[i].title,
                                      style: const TextStyle(fontWeight: FontWeight.w700)),
                                  Text('${s.topHabits[i].doneDates.length} times',
                                      style: const TextStyle(fontSize: 12, color: Colors.black54)),
                                ],
                              ),
                            ),
                            Icon(Icons.workspace_premium_rounded, color: crowns[i]),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 30),
              const ScrollRevealTitle('Consistency beats intensity'),
            ],
          ),
        ),
      ),
    );
  }
}
