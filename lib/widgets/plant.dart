import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Tanaman dalam pot yang digambar dengan CustomPainter (tanpa aset gambar).
/// [stage] 0..4 = Seed, Sprout, Seedling, Growing, Blooming.
class PlantView extends StatelessWidget {
  const PlantView({super.key, required this.stage, this.size = 220, this.showPot = true});
  final int stage;
  final double size;
  final bool showPot;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PlantPainter(stage, showPot)),
    );
  }
}

class _PlantPainter extends CustomPainter {
  _PlantPainter(this.stage, this.showPot);
  final int stage;
  final bool showPot;

  void _leaf(Canvas c, Offset base, double len, double angle, Color color) {
    c.save();
    c.translate(base.dx, base.dy);
    c.rotate(angle);
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(len * 0.35, -len * 0.45, len, 0)
      ..quadraticBezierTo(len * 0.35, len * 0.45, 0, 0);
    c.drawPath(path, Paint()..color = color);
    c.drawLine(
        Offset.zero,
        Offset(len * 0.88, 0),
        Paint()
          ..color = Colors.white.withOpacity(0.35)
          ..strokeWidth = 1.6
          ..style = PaintingStyle.stroke);
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final potTop = showPot ? h * 0.66 : h * 0.88;

    // bayangan
    canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, h * 0.965), width: w * 0.6, height: h * 0.05),
        Paint()..color = Colors.black12);

    // batang
    final stemH = h * (0.10 + 0.085 * stage);
    final top = Offset(cx, potTop - stemH);
    canvas.drawLine(
      Offset(cx, potTop),
      top,
      Paint()
        ..color = const Color(0xFF3F8F3A)
        ..strokeWidth = w * 0.03
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // daun
    const greens = [Color(0xFF5FB04A), Color(0xFF4A9C3F), Color(0xFF6CC055)];
    final pairs = stage + 1;
    for (var i = 0; i < pairs; i++) {
      final y = top.dy + stemH * 0.85 * (i / pairs) + stemH * 0.1;
      final len = w * (0.21 + 0.02 * stage) * (1 - i * 0.07);
      final base = Offset(cx, y);
      _leaf(canvas, base, len, -0.55, greens[i % 3]);
      _leaf(canvas, base, len, math.pi + 0.55, greens[(i + 1) % 3]);
    }

    if (stage == 4) {
      // bunga
      final center = Offset(cx, top.dy - w * 0.02);
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        canvas.drawCircle(
            center + Offset(math.cos(a), math.sin(a)) * w * 0.05,
            w * 0.035,
            Paint()..color = const Color(0xFFF7A8C4));
      }
      canvas.drawCircle(center, w * 0.032, Paint()..color = const Color(0xFFFFD54F));
    } else {
      _leaf(canvas, top, w * (0.14 + 0.02 * stage), -math.pi / 2, greens[2]);
    }

    // tanah
    final potW = w * 0.52;
    canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, potTop), width: potW * 0.95, height: h * 0.07),
        Paint()..color = const Color(0xFF6B4A32));

    if (!showPot) return;

    // badan pot
    final bodyTop = potTop + h * 0.03;
    final bottom = potTop + h * 0.29;
    final body = Path()
      ..moveTo(cx - potW / 2, bodyTop)
      ..lineTo(cx + potW / 2, bodyTop)
      ..lineTo(cx + potW * 0.40, bottom)
      ..quadraticBezierTo(cx, bottom + h * 0.02, cx - potW * 0.40, bottom)
      ..close();
    canvas.drawPath(body, Paint()..color = const Color(0xFFF29A4B));
    // rim
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - potW * 0.56, potTop + h * 0.005, potW * 1.12, h * 0.065),
          const Radius.circular(10)),
      Paint()..color = const Color(0xFFF5A95E),
    );
    // wajah
    final eye = Paint()..color = const Color(0xFF3B2A1E);
    final faceY = bodyTop + (bottom - bodyTop) * 0.45;
    canvas.drawCircle(Offset(cx - potW * 0.17, faceY), w * 0.017, eye);
    canvas.drawCircle(Offset(cx + potW * 0.17, faceY), w * 0.017, eye);
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, faceY + h * 0.02), width: potW * 0.2, height: potW * 0.14),
      0.2,
      math.pi - 0.4,
      false,
      Paint()
        ..color = const Color(0xFF3B2A1E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    final cheek = Paint()..color = const Color(0x55FF6F61);
    canvas.drawCircle(Offset(cx - potW * 0.3, faceY + h * 0.02), w * 0.02, cheek);
    canvas.drawCircle(Offset(cx + potW * 0.3, faceY + h * 0.02), w * 0.02, cheek);
  }

  @override
  bool shouldRepaint(covariant _PlantPainter old) =>
      old.stage != stage || old.showPot != showPot;
}
