import 'package:flutter/material.dart';
import '../theme.dart';

class ScrollRevealTitle extends StatefulWidget {
  const ScrollRevealTitle(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  State<ScrollRevealTitle> createState() => _ScrollRevealTitleState();
}

class _ScrollRevealTitleState extends State<ScrollRevealTitle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900));
  ScrollPosition? _pos;
  double _progress = 0;
  bool _first = true;
  bool _timeBased = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final p = Scrollable.maybeOf(context)?.position;
    if (p != _pos) {
      _pos?.removeListener(_update);
      _pos = p;
      _pos?.addListener(_update);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _pos?.removeListener(_update);
    _intro.dispose();
    super.dispose();
  }

  void _update() {
    if (!mounted) return;
    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.attached || !ro.hasSize) return;
    final top = ro.localToGlobal(Offset.zero).dy;
    final h = MediaQuery.sizeOf(context).height;
    final start = h * 0.92;
    final end = h * 0.62;
    var p = ((start - top) / (start - end)).clamp(0.0, 1.0).toDouble();

final pos = _pos;
if (pos != null &&
    pos.hasPixels &&
    pos.pixels >= pos.maxScrollExtent - 1 &&
    top < h) {
  p = 1.0;
}
    if (_first) {
      _first = false;
      if (p >= 0.99) {
        _timeBased = true;
        _intro.forward();
      }
    }
    if (p != _progress) setState(() => _progress = p);
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style ??
        const TextStyle(
            fontSize: 26,
            height: 1.15,
            fontWeight: FontWeight.w800,
            color: AppColors.ink);
    final words = widget.text.split(' ');
    return AnimatedBuilder(
      animation: _intro,
      builder: (context, _) {
        final prog =
            _timeBased ? Curves.easeOut.transform(_intro.value) : _progress;
        return Wrap(
          runSpacing: 2,
          children: [
            for (var i = 0; i < words.length; i++)
              _word(words[i],
                  (prog * (words.length + 1) - i).clamp(0.0, 1.0).toDouble(),
                  style),
          ],
        );
      },
    );
  }

  Widget _word(String w, double t, TextStyle style) {
    return Padding(
      padding: EdgeInsets.only(right: (style.fontSize ?? 20) * 0.28),
      child: Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 18),
          child: Text(w, style: style),
        ),
      ),
    );
  }
}
