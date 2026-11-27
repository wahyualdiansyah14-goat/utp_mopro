import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/lenis_scroll.dart';
import '../widgets/motion.dart';
import '../widgets/scroll_reveal_title.dart';
import 'quotes_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context, AppState s) async {
    final c = TextEditingController(text: s.userName);
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Your name'),
        content: TextField(controller: c, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, c.text), child: const Text('Save')),
        ],
      ),
    );
    if (res != null) s.setName(res);
  }

  void _achievements(BuildContext context, AppState s) {
    final items = <(String, String, bool)>[
      ('First Leaf', 'Complete your first habit', s.leaves >= 1),
      ('Habit Builder', 'Create 5 habits', s.habits.length >= 5),
      ('7 Day Streak', 'Keep a 7 day streak', s.streak >= 7),
      ('Full Bloom', 'Collect 100 leaves', s.leaves >= 100),
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('My Achievements',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            for (final a in items)
              ListTile(
                leading: Icon(
                  a.$3 ? Icons.emoji_events_rounded : Icons.lock_outline_rounded,
                  color: a.$3 ? const Color(0xFFF5B301) : Colors.black26,
                ),
                title: Text(a.$1, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(a.$2),
              ),
          ],
        ),
      ),
    );
  }

  void _settings(BuildContext context, AppState s) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('App Settings'),
        content: const Text('Reset all habits, progress, and saved quotes to the default data?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              s.resetAll();
              Navigator.pop(ctx);
            },
            child: const Text('Reset', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final initial = s.userName.isEmpty ? '?' : s.userName[0].toUpperCase();

    Widget menu(IconData icon, Color color, String label, VoidCallback onTap, int i) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Appear(
          delay: Duration(milliseconds: 80 * i),
          child: HoverScale(
            scale: 1.02,
            onTap: onTap,
            child: SoftCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              radius: 16,
              child: Row(
                children: [
                  Icon(icon, color: color),
                  const SizedBox(width: 14),
                  Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
                  const Icon(Icons.chevron_right_rounded, color: Colors.black38),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SoftBackground(
      child: SafeArea(
        bottom: false,
        child: LenisScroll(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  onPressed: () => _settings(context, s),
                  icon: const Icon(Icons.settings_rounded, color: AppColors.forest),
                ),
              ),
              Appear(
                child: CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.mint,
                  child: Text(initial,
                      style: const TextStyle(
                          fontSize: 40, fontWeight: FontWeight.w900, color: AppColors.forest)),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => _editName(context, s),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(s.userName,
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.ink)),
                    const SizedBox(width: 6),
                    const Icon(Icons.edit_rounded, size: 16, color: Colors.black45),
                  ],
                ),
              ),
              Text('Level ${s.level} • Plant Lover 🌱',
                  style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 18),
              Appear(
                delay: const Duration(milliseconds: 150),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                      color: const Color(0xFFB9DE8E), borderRadius: BorderRadius.circular(22)),
                  child: Row(
                    children: [
                      Expanded(child: _ProfileStat(Icons.eco_rounded, '${s.leaves}', 'Total Leaves', AppColors.forest)),
                      Container(width: 1, height: 44, color: Colors.black12),
                      Expanded(child: _ProfileStat(Icons.local_fire_department_rounded, '${s.streak}', 'Day Streak', AppColors.orange)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Align(alignment: Alignment.centerLeft, child: ScrollRevealTitle('Your space')),
              const SizedBox(height: 12),
              menu(Icons.emoji_events_rounded, const Color(0xFFF5B301), 'My Achievements',
                  () => _achievements(context, s), 0),
              menu(Icons.bookmark_rounded, AppColors.orange, 'Saved Quotes (${s.savedQuotes.length})',
                  () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const QuotesScreen(initialTab: 1))), 1),
              menu(Icons.settings_rounded, AppColors.forest, 'App Settings',
                  () => _settings(context, s), 2),
              menu(Icons.info_rounded, AppColors.forest, 'About App', () {
                showAboutDialog(
                  context: context,
                  applicationName: 'HabitGarden',
                  applicationVersion: '1.0.0',
                  children: const [
                    Text('Habit tracker dengan konsep kebun. Selesaikan habit, kumpulkan daun, dan tumbuhkan tanamanmu.'),
                  ],
                );
              }, 3),
              menu(Icons.logout_rounded, Colors.redAccent, 'Log Out', s.logout, 4),
              const SizedBox(height: 90),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat(this.icon, this.value, this.label, this.color);
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ],
    );
  }
}
