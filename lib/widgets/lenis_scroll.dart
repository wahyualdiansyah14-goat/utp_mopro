import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Pengganti Lenis: smooth scroll dengan interpolasi (lerp).
/// - Mouse wheel / trackpad (web, desktop, emulator): scroll dihaluskan lewat
///   Ticker yang bergerak menuju target dengan faktor [lerp].
/// - Touch: memakai BouncingScrollPhysics bawaan.
class LenisScroll extends StatefulWidget {
  const LenisScroll({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.lerp = 0.1,
  });

  final Widget child;
  final EdgeInsets padding;
  final double lerp;

  @override
  State<LenisScroll> createState() => _LenisScrollState();
}

class _LenisScrollState extends State<LenisScroll>
    with SingleTickerProviderStateMixin {
  final ScrollController _controller = ScrollController();
  late final Ticker _ticker;
  double _target = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onSignal(PointerSignalEvent e) {
    if (e is! PointerScrollEvent || !_controller.hasClients) return;
    // Daftar lebih dulu agar scroll bawaan Scrollable diabaikan.
    GestureBinding.instance.pointerSignalResolver.register(e, (_) {});
    final pos = _controller.position;
    if (!_ticker.isActive) _target = pos.pixels;
    _target = (_target + e.scrollDelta.dy)
        .clamp(pos.minScrollExtent, pos.maxScrollExtent)
        .toDouble();
    if (!_ticker.isActive) _ticker.start();
  }

  void _tick(Duration _) {
    if (!_controller.hasClients) {
      _ticker.stop();
      return;
    }
    final cur = _controller.position.pixels;
    final diff = _target - cur;
    if (diff.abs() < 0.5) {
      _controller.jumpTo(_target);
      _ticker.stop();
      return;
    }
    _controller.jumpTo(cur + diff * widget.lerp);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      return NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n is ScrollStartNotification &&
              n.dragDetails != null &&
              _ticker.isActive) {
            _ticker.stop(); // user mulai drag dengan jari
          }
          return false;
        },
        child: SingleChildScrollView(
          controller: _controller,
          physics: const BouncingScrollPhysics(),
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerSignal: _onSignal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(padding: widget.padding, child: widget.child),
            ),
          ),
        ),
      );
    });
  }
}
