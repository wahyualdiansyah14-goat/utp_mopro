import 'package:flutter/material.dart';
import '../theme.dart';

class SoftBackground extends StatelessWidget {
  const SoftBackground({super.key, required this.child, this.colors});
  final Widget child;
  final List<Color>? colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors ?? const [Color(0xFFE6F3D2), AppColors.cream],
        ),
      ),
      child: child,
    );
  }
}

class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
    this.color,
  });
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white.withOpacity(0.88),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(color: Color(0x14000000), blurRadius: 14, offset: Offset(0, 6)),
        ],
      ),
      child: child,
    );
  }
}

class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, required this.color, this.size = 44});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: color, size: size * 0.55),
    );
  }
}

class HillsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFFA6D173);
    canvas.drawOval(
        Rect.fromLTWH(-size.width * 0.2, size.height * 0.55, size.width, size.height * 0.9), p);
    p.color = const Color(0xFF84BE55);
    canvas.drawOval(
        Rect.fromLTWH(size.width * 0.25, size.height * 0.68, size.width * 1.1, size.height * 0.9), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class Hills extends StatelessWidget {
  const Hills({super.key, this.height = 220});
  final double height;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: CustomPaint(painter: HillsPainter()),
        ),
      );
}
