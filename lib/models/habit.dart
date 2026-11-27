import 'package:flutter/material.dart';

String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class HabitIcon {
  final IconData icon;
  final Color color;
  const HabitIcon(this.icon, this.color);
}

const Map<String, HabitIcon> habitIcons = {
  'book': HabitIcon(Icons.menu_book_rounded, Color(0xFFE5677B)),
  'water': HabitIcon(Icons.water_drop_rounded, Color(0xFF3F9BE0)),
  'fitness': HabitIcon(Icons.fitness_center_rounded, Color(0xFFF08A3C)),
  'laptop': HabitIcon(Icons.laptop_mac_rounded, Color(0xFF7A62D6)),
  'sleep': HabitIcon(Icons.nightlight_round, Color(0xFF6C5CC7)),
  'run': HabitIcon(Icons.directions_run_rounded, Color(0xFF2FA37A)),
  'meditate': HabitIcon(Icons.self_improvement_rounded, Color(0xFFC77CC0)),
  'food': HabitIcon(Icons.restaurant_rounded, Color(0xFFD4A017)),
};

class Habit {
  final String id;
  String title;
  String icon;
  final Set<String> doneDates;

  Habit({
    required this.id,
    required this.title,
    required this.icon,
    Set<String>? doneDates,
  }) : doneDates = doneDates ?? <String>{};

  HabitIcon get style => habitIcons[icon] ?? habitIcons['book']!;
  bool doneOn(String key) => doneDates.contains(key);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'icon': icon,
        'done': doneDates.toList(),
      };

  factory Habit.fromJson(Map<String, dynamic> j) => Habit(
        id: j['id'] as String,
        title: j['title'] as String,
        icon: j['icon'] as String,
        doneDates: (j['done'] as List).cast<String>().toSet(),
      );
}
