import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/quote.dart';
import '../state/app_state.dart';
import '../theme.dart';
import 'common.dart';
import 'motion.dart';


class QuoteCard extends StatelessWidget {
  const QuoteCard(this.quote, {super.key});
  final Quote quote;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final saved = s.isBookmarked(quote);
    return HoverScale(
      scale: 1.02,
      child: SoftCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2, right: 10),
              child: Icon(Icons.format_quote_rounded, color: AppColors.leaf, size: 28),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    quote.text,
                    style: const TextStyle(
                        fontSize: 15, height: 1.4, fontStyle: FontStyle.italic, color: AppColors.ink),
                  ),
                  const SizedBox(height: 8),
                  Text('— ${quote.author}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, color: AppColors.forest)),
                ],
              ),
            ),
            IconButton(
              tooltip: saved ? 'Remove bookmark' : 'Save quote',
              onPressed: () => s.toggleBookmark(quote),
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                child: Icon(
                  saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  key: ValueKey(saved),
                  color: saved ? AppColors.orange : Colors.black45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
