import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/rizz_colors.dart';

/// Vector backdrop for the entry screen: warm cream, a terracotta sun with
/// orbit rings, faint topographic lines and a smiling shopping bag with double
/// handles, a real orange side panel and a small sparkle. Everything is painted
/// with [CustomPainter] so it stays sharp on any screen without a bitmap.
class AuthBackdrop extends StatelessWidget {
  const AuthBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return const ClipRect(
      child: RepaintBoundary(
        child: CustomPaint(painter: _AuthArtPainter(), size: Size.infinite),
      ),
    );
  }
}

class _AuthArtPainter extends CustomPainter {
  const _AuthArtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    _paintBase(canvas, size);
    paintTopoContours(
      canvas,
      size,
      color: const Color(0xFFE8DDC9),
      opacity: 0.28,
    );
    _paintSun(canvas, size);
    _paintCornerArcs(canvas, size);
    _paintBag(canvas, size);
    _paintSparkle(canvas, size);
  }

  void _paintBase(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF8F1E4), Color(0xFFF5EDDD), Color(0xFFF7EFDF)],
          stops: [0, 0.55, 1],
        ).createShader(rect),
    );
  }

  void _paintSun(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.87, h * 0.105);

    // Soft halo so the sun melts into the cream.
    canvas.drawCircle(
      center,
      w * 0.50,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFF7B45F).withValues(alpha: 0.34),
            const Color(0xFFF7B45F).withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: w * 0.50)),
    );

    // Faint orbit circles around the whole composition.
    final orbit = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = const Color(0xFFE7C79B).withValues(alpha: 0.55);
    canvas.drawCircle(Offset(w * 0.63, h * 0.215), w * 0.47, orbit);
    canvas.drawCircle(Offset(w * 0.63, h * 0.215), w * 0.58, orbit);

    // Cream band that sweeps behind the bag.
    final band = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFFFFBF2).withValues(alpha: 0.62);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w * 0.62, h * 0.20), radius: w * 0.37),
      math.pi * 0.62,
      math.pi * 0.95,
      false,
      band,
    );

    // The sun itself, with a warm vertical gradient.
    final sunRect = Rect.fromCircle(center: center, radius: w * 0.30);
    canvas.drawCircle(
      center,
      w * 0.30,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFC271), Color(0xFFF7A145), Color(0xFFF18F2F)],
        ).createShader(sunRect),
    );

    // Thin white ring sitting on the sun edge.
    canvas.drawCircle(
      center,
      w * 0.335,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.45),
    );
  }

  void _paintCornerArcs(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Bottom-left orange corner, cropped by the screen edge.
    final corner = Offset(-w * 0.06, h * 1.035);
    canvas.drawCircle(
      corner,
      w * 0.29,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF9A94F), Color(0xFFEE861F)],
        ).createShader(Rect.fromCircle(center: corner, radius: w * 0.29)),
    );
    canvas.drawCircle(
      corner,
      w * 0.40,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.045
        ..color = const Color(0xFFFFF9EE).withValues(alpha: 0.55),
    );

    // A calm cream arc in the bottom-right corner.
    canvas.drawCircle(
      Offset(w * 1.08, h * 0.98),
      w * 0.20,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.035
        ..color = const Color(0xFFF3E4CC).withValues(alpha: 0.8),
    );
  }

  void _paintBag(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final s = w / 390;
    final center = Offset(w * 0.5, h * 0.335);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(s);

    // Ground shadow.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 134), width: 236, height: 30),
      Paint()
        ..color = const Color(0xFFB78A50).withValues(alpha: 0.26)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // Double black handle, drawn before the body so the ends tuck behind it.
    final handle = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF141414);
    final outer = Path()
      ..moveTo(-38, -20)
      ..cubicTo(-38, -108, 38, -108, 38, -20);
    canvas.drawPath(outer, handle..strokeWidth = 11);
    final inner = Path()
      ..moveTo(-18, -20)
      ..cubicTo(-18, -84, 18, -84, 18, -20);
    canvas.drawPath(inner, handle..strokeWidth = 7);

    // Orange side panel: the bag is a folded paper tote, not a flat icon.
    final side = Path()
      ..moveTo(58, -22)
      ..lineTo(94, -6)
      ..lineTo(112, 106)
      ..lineTo(78, 120)
      ..close();
    canvas.drawPath(
      side,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFBA346), Color(0xFFF1871F), Color(0xFFE4740F)],
        ).createShader(const Rect.fromLTRB(58, -22, 112, 120)),
    );
    canvas.drawPath(
      side,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF141414),
    );

    // Front face: slightly wider at the base, soft cream gradient.
    final front = Path()
      ..moveTo(-52, -22)
      ..lineTo(52, -22)
      ..quadraticBezierTo(64, -22, 66, -9)
      ..lineTo(80, 107)
      ..quadraticBezierTo(82, 120, 68, 120)
      ..lineTo(-68, 120)
      ..quadraticBezierTo(-82, 120, -80, 107)
      ..lineTo(-66, -9)
      ..quadraticBezierTo(-64, -22, -52, -22)
      ..close();
    canvas.drawPath(
      front,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF9EDD9), Color(0xFFF2E2C8), Color(0xFFE9D4B2)],
        ).createShader(const Rect.fromLTRB(-82, -22, 82, 120)),
    );

    // Soft shading along the base, clipped to the front face.
    canvas.save();
    canvas.clipPath(front);
    canvas.drawRect(
      const Rect.fromLTRB(-90, 86, 90, 124),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFB78A50).withValues(alpha: 0),
            const Color(0xFFB78A50).withValues(alpha: 0.16),
          ],
        ).createShader(const Rect.fromLTRB(-90, 86, 90, 124)),
    );
    canvas.restore();

    canvas.drawPath(
      front,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF141414),
    );

    // Top fold highlight.
    canvas.drawLine(
      const Offset(-58, -15),
      const Offset(58, -15),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 4
        ..color = Colors.white.withValues(alpha: 0.5),
    );

    // Grommets where the handles meet the bag.
    for (final x in const [-38.0, 38.0]) {
      canvas.drawCircle(
        Offset(x, -20),
        7.5,
        Paint()..color = const Color(0xFF141414),
      );
      canvas.drawCircle(
        Offset(x, -20),
        3.2,
        Paint()..color = const Color(0xFFE8D3B2),
      );
    }

    // The orange smile.
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, 34), width: 90, height: 64),
      0.17 * math.pi,
      0.66 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 10
        ..color = RizzColors.orange,
    );

    canvas.restore();
  }

  void _paintSparkle(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final s = w / 390;
    final origin = Offset(w * 0.5, h * 0.335);

    void ray(Offset from, Offset to, double width) {
      canvas.drawLine(
        origin + from * s,
        origin + to * s,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width * s
          ..color = RizzColors.orange,
      );
    }

    ray(const Offset(-122, -46), const Offset(-104, -72), 9);
    ray(const Offset(-104, -30), const Offset(-82, -48), 9);
    ray(const Offset(-130, -12), const Offset(-114, -24), 7);
  }

  @override
  bool shouldRepaint(covariant _AuthArtPainter oldDelegate) => false;
}

/* -------------------------------------------------------------------------- */
/*                             SHARED BACKGROUND                              */
/* -------------------------------------------------------------------------- */

/// Faint topographic loops used by the entry and splash screens. They are
/// generated from a handful of centres, so the pattern feels organic without
/// shipping an image.
void paintTopoContours(
  Canvas canvas,
  Size size, {
  Color color = const Color(0xFFE8DDC9),
  double opacity = 0.5,
  double strokeWidth = 1.1,
}) {
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = strokeWidth
    ..color = color.withValues(alpha: opacity);

  final w = size.width;
  final h = size.height;
  final groups = <(Offset, double, int)>[
    (Offset(w * 0.16, h * 0.09), w * 0.14, 12),
    (Offset(w * 0.94, h * 0.42), w * 0.20, 9),
    (Offset(w * 0.30, h * 0.90), w * 0.18, 8),
    (Offset(w * 0.02, h * 0.62), w * 0.11, 6),
  ];

  for (final (center, base, rings) in groups) {
    for (var i = 0; i < rings; i++) {
      canvas.drawPath(_blob(center, base + i * base * 0.30, i * 0.7), paint);
    }
  }
}

Path _blob(Offset center, double radius, double phase) {
  final path = Path();
  const steps = 84;
  for (var i = 0; i <= steps; i++) {
    final angle = i / steps * math.pi * 2;
    final wobble =
        1 + 0.13 * math.sin(3 * angle + phase) + 0.06 * math.sin(5 * angle);
    final dx = math.cos(angle) * radius * 1.32 * wobble;
    final dy = math.sin(angle) * radius * 0.92 * wobble;
    final point = Offset(center.dx + dx, center.dy + dy);
    if (i == 0) {
      path.moveTo(point.dx, point.dy);
    } else {
      path.lineTo(point.dx, point.dy);
    }
  }
  path.close();
  return path;
}

/// The multicolour Google "G", drawn as four arcs and the blue bar.
class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key, this.size = 19});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CustomPaint(painter: _GoogleMarkPainter()),
    );
  }
}

class _GoogleMarkPainter extends CustomPainter {
  const _GoogleMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.width;
    final stroke = side * 0.19;
    final radius = side * 0.36;
    final center = Offset(side / 2, side / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);

    void arc(double startDeg, double sweepDeg, Color color) {
      canvas.drawArc(
        rect,
        startDeg * math.pi / 180,
        sweepDeg * math.pi / 180,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = color,
      );
    }

    arc(283, 72, const Color(0xFF4285F4)); // blue: top-right to east
    arc(193, 90, const Color(0xFFEA4335)); // red: top
    arc(103, 90, const Color(0xFFFBBC05)); // yellow: left
    arc(13, 90, const Color(0xFF34A853)); // green: bottom

    canvas.drawRect(
      Rect.fromLTWH(
        center.dx,
        center.dy - stroke / 2,
        radius + stroke / 2,
        stroke,
      ),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(covariant _GoogleMarkPainter oldDelegate) => false;
}

/// The Apple glyph from the Material icon set.
class AppleMark extends StatelessWidget {
  const AppleMark({super.key, this.size = 20, this.color = RizzColors.canvas});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.apple, size: size, color: color);
  }
}
