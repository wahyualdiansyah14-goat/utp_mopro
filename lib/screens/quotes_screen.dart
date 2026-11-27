import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/quote.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/lenis_scroll.dart';
import '../widgets/motion.dart';
import '../widgets/quote_card.dart';
import '../widgets/scroll_reveal_title.dart';

/// Opsi 3: data dari Public API (DummyJSON) + bookmark & cache di Local Storage.
class QuotesScreen extends StatefulWidget {
  const QuotesScreen({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  State<QuotesScreen> createState() => _QuotesScreenState();
}

class _QuotesScreenState extends State<QuotesScreen> with SingleTickerProviderStateMixin {
  late final TabController _tab =
      TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
  bool _loading = true;
  bool _offline = false;
  String? _error;
  List<Quote> _quotes = [];

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    final s = context.read<AppState>();
    try {
      final list = await s.fetchQuotes();
      _quotes = list;
      _offline = false;
      _error = null;
    } catch (e) {
      final cached = s.cachedQuotes;
      if (cached.isNotEmpty) {
        _quotes = cached; // fallback ke data tersimpan (Local Storage)
        _offline = true;
        _error = null;
      } else {
        _error = 'Failed to load quotes. Please check your internet connection.';
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  void _refresh() {
    setState(() => _loading = true);
    _fetch();
  }

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<AppState>().savedQuotes;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inspiration'),
        actions: [
          IconButton(onPressed: _loading ? null : _refresh, icon: const Icon(Icons.refresh_rounded)),
        ],
        bottom: TabBar(
          controller: _tab,
          labelColor: AppColors.forest,
          indicatorColor: AppColors.forest,
          tabs: const [Tab(text: 'Discover'), Tab(text: 'Saved')],
        ),
      ),
      body: SoftBackground(
        child: TabBarView(
          controller: _tab,
          children: [_discover(), _savedTab(saved)],
        ),
      ),
    );
  }

  Widget _discover() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.forest));
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, size: 56, color: Colors.black38),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(160, 48)),
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }
    return LenisScroll(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_offline)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: const Color(0xFFFFF1D6), borderRadius: BorderRadius.circular(14)),
              child: const Row(
                children: [
                  Icon(Icons.wifi_off_rounded, size: 18),
                  SizedBox(width: 8),
                  Expanded(child: Text('Offline — showing cached quotes.')),
                ],
              ),
            ),
          const ScrollRevealTitle('Words to help you grow'),
          const SizedBox(height: 14),
          for (var i = 0; i < _quotes.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Appear(
                delay: Duration(milliseconds: 60 * (i > 8 ? 8 : i)),
                child: QuoteCard(_quotes[i]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _savedTab(List<Quote> saved) {
    if (saved.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bookmark_border_rounded, size: 56, color: Colors.black38),
              SizedBox(height: 12),
              Text('No saved quotes yet.\nTap the bookmark icon to save your favorites.',
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }
    return LenisScroll(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ScrollRevealTitle('Your saved quotes'),
          const SizedBox(height: 14),
          for (var i = 0; i < saved.length; i++)
            Padding(
              key: ValueKey(saved[i].id),
              padding: const EdgeInsets.only(bottom: 12),
              child: Appear(
                delay: Duration(milliseconds: 60 * (i > 8 ? 8 : i)),
                child: QuoteCard(saved[i]),
              ),
            ),
        ],
      ),
    );
  }
}
