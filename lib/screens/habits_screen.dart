import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/lenis_scroll.dart';
import '../widgets/motion.dart';
import '../widgets/scroll_reveal_title.dart';
import 'checkin_screen.dart';

/// Halaman 3: daftar habit (CRUD + filter), disimpan di Local Storage.
class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final list = s.habits.where((h) {
      final done = h.doneOn(s.todayKey);
      if (_filter == 'Done') return done;
      if (_filter == 'Pending') return !done;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Habits'),
        actions: [
          IconButton(
            onPressed: () => showAddHabitSheet(context),
            icon: const CircleAvatar(
                backgroundColor: AppColors.forest,
                radius: 16,
                child: Icon(Icons.add, color: Colors.white, size: 20)),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: SoftBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Row(
                  children: [
                    for (final f in const ['All', 'Done', 'Pending'])
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: ChoiceChip(
                          label: Text(f),
                          selected: _filter == f,
                          showCheckmark: false,
                          selectedColor: AppColors.forest,
                          backgroundColor: Colors.white70,
                          labelStyle: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: _filter == f ? Colors.white : AppColors.ink),
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: LenisScroll(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ScrollRevealTitle('Small steps every day'),
                      const SizedBox(height: 14),
                      if (list.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 40),
                          child: Center(child: Text('Nothing here yet 🌱')),
                        ),
                      for (var i = 0; i < list.length; i++)
                        Padding(
                          key: ValueKey(list[i].id),
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Appear(
                            delay: Duration(milliseconds: 70 * i),
                            child: _HabitTile(habit: list[i]),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: HoverScale(
                  child: FilledButton.icon(
                    onPressed: () => showAddHabitSheet(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Habit'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  const _HabitTile({required this.habit});
  final Habit habit;

  @override
  Widget build(BuildContext context) {
    final s = context.read<AppState>();
    final done = habit.doneOn(s.todayKey);
    return HoverScale(
      scale: 1.02,
      child: SoftCard(
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
        child: Row(
          children: [
            IconBadge(icon: habit.style.icon, color: habit.style.color, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(habit.title,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const Text('Target: Daily',
                      style: TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              ),
            ),
            Switch(
              value: done,
              activeTrackColor: AppColors.forest,
              activeColor: Colors.white,
              onChanged: (_) {
                final newly = s.toggle(habit.id);
                if (newly) {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => CheckInScreen(habitTitle: habit.title)));
                }
              },
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (v) async {
                if (v == 'rename') {
                  final c = TextEditingController(text: habit.title);
                  final res = await showDialog<String>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Rename habit'),
                      content: TextField(controller: c, autofocus: true),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, c.text),
                            child: const Text('Save')),
                      ],
                    ),
                  );
                  if (res != null) s.renameHabit(habit.id, res);
                } else {
                  s.deleteHabit(habit.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('"${habit.title}" deleted')));
                  }
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'rename', child: Text('Rename')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showAddHabitSheet(BuildContext context) {
  final controller = TextEditingController();
  var selected = 'book';
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.cream,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('New habit',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.ink)),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'e.g. Meditate 10 min',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final e in habitIcons.entries)
                  GestureDetector(
                    onTap: () => setSheet(() => selected = e.key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: e.value.color.withOpacity(selected == e.key ? 0.25 : 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: selected == e.key ? e.value.color : Colors.transparent,
                            width: 2),
                      ),
                      child: Icon(e.value.icon, color: e.value.color),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) return;
                context.read<AppState>().addHabit(controller.text, selected);
                Navigator.pop(ctx);
              },
              child: const Text('Save Habit'),
            ),
          ],
        ),
      ),
    ),
  );
}
