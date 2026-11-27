import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../models/quote.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/lenis_scroll.dart';
import '../widgets/motion.dart';
import '../widgets/plant.dart';
import '../widgets/quote_card.dart';
import '../widgets/scroll_reveal_title.dart';
import 'checkin_screen.dart';
import 'habits_screen.dart';
import 'quotes_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 11) return 'Good morning!';
    if (h < 15) return 'Good afternoon!';
    if (h < 19) return 'Good evening!';
    return 'Good night!';
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final total = s.habits.length;
    final done = s.doneToday;
    final progress = total == 0 ? 0.0 : done / total;

    return SoftBackground(
      child: SafeArea(
        bottom: false,
        child: LenisScroll(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_greeting(),
                            style: const TextStyle(
                                fontSize: 15, color: AppColors.ink)),
                        const SizedBox(height: 2),
                        const ScrollRevealTitle("Let's grow your garden"),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('No new notifications'))),
                    icon:
                        const Icon(Icons.notifications_none_rounded, size: 28),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Progress card
              Appear(
                child: HoverScale(
                  scale: 1.02,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 18, 8, 18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      gradient: const LinearGradient(
                          colors: [Color(0xFF5BAA46), Color(0xFF3C8A3F)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Today's Progress",
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 15)),
                              Text('$done / $total',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 38,
                                      fontWeight: FontWeight.w800)),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: progress),
                                  duration: const Duration(milliseconds: 900),
                                  curve: Curves.easeOutCubic,
                                  builder: (_, v, __) =>
                                      LinearProgressIndicator(
                                    value: v,
                                    minHeight: 9,
                                    backgroundColor: Colors.white24,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        PlantView(stage: s.plantStage, size: 120),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: Appear(
                      delay: const Duration(milliseconds: 120),
                      child: HoverScale(
                        child: _StatTile(
                            icon: Icons.local_fire_department_rounded,
                            color: AppColors.orange,
                            label: 'Streak',
                            value: '${s.streak} days'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Appear(
                      delay: const Duration(milliseconds: 220),
                      child: HoverScale(
                        child: _StatTile(
                            icon: Icons.star_rounded,
                            color: const Color(0xFFF5B301),
                            label: 'Total Habits',
                            value: '${s.totalCheckIns} times'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),

              Row(
                children: [
                  const Expanded(child: ScrollRevealTitle("Today's Habits")),
                  TextButton(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const HabitsScreen())),
                    child: const Text('See All >',
                        style: TextStyle(
                            color: AppColors.forest,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (s.habits.isEmpty)
                const Text('No habits yet. Tap "See All" to add one.'),
              for (var i = 0; i < s.habits.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Appear(
                    delay: Duration(milliseconds: 80 * i),
                    child: _HabitRow(habit: s.habits[i]),
                  ),
                ),
              const SizedBox(height: 22),

              const ScrollRevealTitle('Daily Inspiration'),
              const SizedBox(height: 12),
              const Appear(child: _DailyQuote()),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const QuotesScreen())),
                  icon: const Icon(Icons.auto_stories_rounded,
                      color: AppColors.forest),
                  label: const Text('Explore more quotes',
                      style: TextStyle(
                          color: AppColors.forest,
                          fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 36),
              const ScrollRevealTitle('Small habits grow a big garden'),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(
      {required this.icon,
      required this.color,
      required this.label,
      required this.value});
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          IconBadge(icon: icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        const TextStyle(fontSize: 12, color: Colors.black54)),
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitRow extends StatelessWidget {
  const _HabitRow({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    final done = habit.doneOn(s.todayKey);
    return HoverScale(
      scale: 1.02,
      onTap: () {
        final newly = s.toggle(habit.id);
        if (newly) {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => CheckInScreen(habitTitle: habit.title)));
        }
      },
      child: SoftCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        radius: 16,
        child: Row(
          children: [
            Icon(habit.style.icon, color: habit.style.color),
            const SizedBox(width: 14),
            Expanded(
              child: Text(habit.title,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      decoration: done ? TextDecoration.lineThrough : null,
                      color: done ? Colors.black45 : AppColors.ink)),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: done
                  ? const Icon(Icons.check_circle_rounded,
                      key: ValueKey('on'), color: AppColors.forest, size: 28)
                  : const Icon(Icons.radio_button_unchecked_rounded,
                      key: ValueKey('off'), color: Colors.black26, size: 28),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quote harian dari Public API (menangani loading, error, dan retry).
class _DailyQuote extends StatefulWidget {
  const _DailyQuote();

  @override
  State<_DailyQuote> createState() => _DailyQuoteState();
}

class _DailyQuoteState extends State<_DailyQuote> {
  late Future<Quote> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<AppState>().dailyQuote();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Quote>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const SoftCard(
            child: SizedBox(
              height: 90,
              child: Center(
                  child: CircularProgressIndicator(color: AppColors.forest)),
            ),
          );
        }
        if (snap.hasError || !snap.hasData) {
          return SoftCard(
            child: Column(
              children: [
                const Icon(Icons.cloud_off_rounded,
                    color: Colors.black45, size: 32),
                const SizedBox(height: 6),
                const Text(
                    "Couldn't load today's quote.\nCheck your internet connection.",
                    textAlign: TextAlign.center),
                TextButton.icon(
                  onPressed: () => setState(() {
                    _future =
                        context.read<AppState>().dailyQuote(refresh: true);
                  }),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try again'),
                ),
              ],
            ),
          );
        }
        return QuoteCard(snap.data!);
      },
    );
  }
}
