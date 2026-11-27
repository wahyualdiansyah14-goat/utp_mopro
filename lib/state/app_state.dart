import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';
import '../models/quote.dart';
import '../services/quote_service.dart';

/// State utama + Local Storage (SharedPreferences) + data dari Public API.
class AppState extends ChangeNotifier {
  AppState._(this._prefs);
  final SharedPreferences _prefs;
  final QuoteService _service = QuoteService();

  List<Habit> habits = [];
  List<Quote> savedQuotes = [];
  String userName = 'Wahyu Aldiansyah';
  bool onboarded = false;

  static const stageLeaves = [0, 10, 30, 60, 100];
  static const stageNames = ['Seed', 'Sprout', 'Seedling', 'Growing', 'Blooming'];

  static Future<AppState> load() async {
    final s = AppState._(await SharedPreferences.getInstance());
    s._read();
    return s;
  }

  // ---------------------------------------------------------------- storage
  void _read() {
    onboarded = _prefs.getBool('onboarded') ?? false;
    userName = _prefs.getString('userName') ?? userName;

    final rawHabits = _prefs.getString('habits');
    if (rawHabits == null) {
      habits = _seed();
      _saveHabits();
    } else {
      habits = (jsonDecode(rawHabits) as List)
          .map((e) => Habit.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    final rawQuotes = _prefs.getString('savedQuotes');
    if (rawQuotes != null) {
      savedQuotes = (jsonDecode(rawQuotes) as List)
          .map((e) => Quote.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }
  }

  void _saveHabits() => _prefs.setString(
      'habits', jsonEncode(habits.map((h) => h.toJson()).toList()));
  void _saveQuotes() => _prefs.setString(
      'savedQuotes', jsonEncode(savedQuotes.map((q) => q.toJson()).toList()));

  DateTime _daysAgo(int n) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - n);
  }

  List<Habit> _seed() {
    Habit make(String id, String title, String icon, List<int> offsets) =>
        Habit(
          id: id,
          title: title,
          icon: icon,
          doneDates: offsets.map((o) => dateKey(_daysAgo(o))).toSet(),
        );
    return [
      make('h1', 'Read 10 pages', 'book', [0, 1, 2, 3, 4, 5, 6]),
      make('h2', 'Drink 8 glasses', 'water', [0, 1, 2, 4, 5, 6]),
      make('h3', 'Exercise 20 min', 'fitness', [0, 1, 3, 5]),
      make('h4', 'Study Flutter', 'laptop', [1, 2, 6]),
      make('h5', 'Sleep on time', 'sleep', [1, 4]),
    ];
  }

  // ---------------------------------------------------------------- profile
  void completeOnboarding() {
    onboarded = true;
    _prefs.setBool('onboarded', true);
    notifyListeners();
  }

  void logout() {
    onboarded = false;
    _prefs.setBool('onboarded', false);
    notifyListeners();
  }

  void setName(String name) {
    if (name.trim().isEmpty) return;
    userName = name.trim();
    _prefs.setString('userName', userName);
    notifyListeners();
  }

  void resetAll() {
    habits = _seed();
    savedQuotes = [];
    _saveHabits();
    _saveQuotes();
    notifyListeners();
  }

  // ----------------------------------------------------------------- habits
  /// Mengembalikan true jika habit baru saja diselesaikan hari ini.
  bool toggle(String id) {
    final h = habits.firstWhere((e) => e.id == id);
    final key = dateKey(DateTime.now());
    final newlyDone = !h.doneOn(key);
    newlyDone ? h.doneDates.add(key) : h.doneDates.remove(key);
    _saveHabits();
    notifyListeners();
    return newlyDone;
  }

  void addHabit(String title, String icon) {
    habits.add(Habit(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      icon: icon,
    ));
    _saveHabits();
    notifyListeners();
  }

  void renameHabit(String id, String title) {
    if (title.trim().isEmpty) return;
    habits.firstWhere((h) => h.id == id).title = title.trim();
    _saveHabits();
    notifyListeners();
  }

  void deleteHabit(String id) {
    habits.removeWhere((h) => h.id == id);
    _saveHabits();
    notifyListeners();
  }

  // ------------------------------------------------------------- statistics
  String get todayKey => dateKey(DateTime.now());
  int get doneToday => habits.where((h) => h.doneOn(todayKey)).length;
  int get totalCheckIns => habits.fold(0, (a, h) => a + h.doneDates.length);
  int get leaves => totalCheckIns;
  int get level => 1 + leaves ~/ 25;

  int get streak {
    bool anyOn(int ago) => habits.any((h) => h.doneOn(dateKey(_daysAgo(ago))));
    var i = anyOn(0) ? 0 : 1;
    var count = 0;
    while (anyOn(i)) {
      count++;
      i++;
    }
    return count;
  }

  int get plantStage {
    var stage = 0;
    for (var i = 0; i < stageLeaves.length; i++) {
      if (leaves >= stageLeaves[i]) stage = i;
    }
    return stage;
  }

  String get stageName => stageNames[plantStage];
  int? get leavesToNext => plantStage >= stageLeaves.length - 1
      ? null
      : stageLeaves[plantStage + 1] - leaves;
  double get stageProgress {
    if (plantStage >= stageLeaves.length - 1) return 1;
    final cur = stageLeaves[plantStage];
    final next = stageLeaves[plantStage + 1];
    return ((leaves - cur) / (next - cur)).clamp(0.0, 1.0);
  }

  double rateRange(int days, {int offset = 0}) {
    if (habits.isEmpty) return 0;
    var done = 0;
    for (var i = offset; i < offset + days; i++) {
      final k = dateKey(_daysAgo(i));
      done += habits.where((h) => h.doneOn(k)).length;
    }
    return done / (habits.length * days);
  }

  static int rangeDays(int range) => range == 0 ? 7 : (range == 1 ? 30 : 365);

  double completion(int range) => rateRange(rangeDays(range));
  double change(int range) =>
      rateRange(rangeDays(range)) -
      rateRange(rangeDays(range), offset: rangeDays(range));

  /// range: 0 = 7D, 1 = 30D, 2 = 1Y
  List<double> bars(int range) {
    if (habits.isEmpty) {
      return List.filled(range == 0 ? 7 : (range == 1 ? 6 : 12), 0.0);
    }
    if (range == 0) {
      return [for (var i = 6; i >= 0; i--) rateRange(1, offset: i)];
    }
    if (range == 1) {
      return [for (var b = 5; b >= 0; b--) rateRange(5, offset: b * 5)];
    }
    final now = DateTime.now();
    return [
      for (var m = 11; m >= 0; m--)
        () {
          final first = DateTime(now.year, now.month - m, 1);
          var days = DateTime(first.year, first.month + 1, 0).day;
          if (m == 0) days = now.day;
          var done = 0;
          for (var d = 1; d <= days; d++) {
            final k = dateKey(DateTime(first.year, first.month, d));
            done += habits.where((h) => h.doneOn(k)).length;
          }
          return done / (habits.length * days);
        }()
    ];
  }

  List<String> barLabels(int range) {
    if (range == 0) {
      const w = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return [for (var i = 6; i >= 0; i--) w[_daysAgo(i).weekday - 1]];
    }
    if (range == 1) return [for (var b = 5; b >= 0; b--) '-${(b + 1) * 5}d'];
    const m = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
    final now = DateTime.now();
    return [
      for (var i = 11; i >= 0; i--)
        m[DateTime(now.year, now.month - i, 1).month - 1]
    ];
  }

  List<Habit> get topHabits {
    final list = [...habits]
      ..sort((a, b) => b.doneDates.length.compareTo(a.doneDates.length));
    return list.take(3).toList();
  }

  // ------------------------------------------------- Public API + local cache
  Future<Quote>? _daily;

  Future<Quote> dailyQuote({bool refresh = false}) {
    if (refresh || _daily == null) {
      _daily = _service.random().catchError((Object e) {
        _daily = null; // supaya bisa dicoba lagi
        throw e;
      });
    }
    return _daily!;
  }

  List<Quote> get cachedQuotes {
    final raw = _prefs.getString('cachedQuotes');
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Quote.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<Quote>> fetchQuotes() async {
    final list = await _service.list(limit: 20, skip: Random().nextInt(1400));
    _prefs.setString(
        'cachedQuotes', jsonEncode(list.map((q) => q.toJson()).toList()));
    return list;
  }

  bool isBookmarked(Quote q) => savedQuotes.any((e) => e.id == q.id);

  void toggleBookmark(Quote q) {
    if (isBookmarked(q)) {
      savedQuotes.removeWhere((e) => e.id == q.id);
    } else {
      savedQuotes.insert(0, q);
    }
    _saveQuotes();
    notifyListeners();
  }
}
