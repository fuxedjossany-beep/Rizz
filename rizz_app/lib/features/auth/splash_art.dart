import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/rizz_colors.dart';
import 'auth_art.dart';

/// Light launch backdrop: off-white paper with the same faint topographic
/// lines used on the entry screen. No gradients, no dark shell — the logo is
/// the only dark element, exactly like the brand reference.
class SplashBackdrop extends StatelessWidget {
  const SplashBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return const ClipRect(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _SplashBackdropPainter(),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _SplashBackdropPainter extends CustomPainter {
  const _SplashBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF9F8F4),
    );
    paintTopoContours(
      canvas,
      size,
      color: const Color(0xFFE9E6DF),
      opacity: 0.55,
      strokeWidth: 1.0,
    );
    // A barely-there warm wash behind the wordmark keeps it from feeling flat.
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.5),
      size.width * 0.42,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                const Color(0xFFF3EEE2).withValues(alpha: 0.55),
                const Color(0xFFF3EEE2).withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(
                center: Offset(size.width * 0.5, size.height * 0.5),
                radius: size.width * 0.42,
              ),
            ),
    );
  }

  @override
  bool shouldRepaint(covariant _SplashBackdropPainter oldDelegate) => false;
}

/// The RIZZ wordmark, painted as rounded strokes. At [progress] 0 only the
/// orange dot and the "r" are visible; the remaining letters scale and fade in
/// while the mark slides to its final centred position.
class RizzWordmark extends StatelessWidget {
  const RizzWordmark({super.key, required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WordmarkPainter(progress: progress),
      size: const Size(150, 69),
    );
  }
}

class _WordmarkPainter extends CustomPainter {
  const _WordmarkPainter({required this.progress});

  final double progress;

  static const _designWidth = 144.0;
  static const _ink = Color(0xFF1A1A1A);
  static const _orange = RizzColors.orange;

  double _window(double start, double end) =>
      ((progress - start) / (end - start)).clamp(0.0, 1.0);

  double _ease(double t) => Curves.easeOutCubic.transform(t);

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / _designWidth;
    canvas.save();
    canvas.scale(k);

    final dotIn = _ease(_window(0.01, 0.18));
    // The dot starts above the "r" and travels to its final place above the
    // "i" as the rest of the word appears.
    final dotX = 41 + (61 - 41) * _ease(_window(0.22, 0.44));
    canvas.drawCircle(
      Offset(dotX, 8),
      6.4 * (0.6 + 0.4 * dotIn),
      Paint()..color = _orange.withValues(alpha: dotIn),
    );

    _letter(canvas, _ease(_window(0.02, 0.20)), const Offset(27, 34), _paintR);
    _letter(canvas, _ease(_window(0.26, 0.44)), const Offset(61, 34), _paintI);
    _letter(
      canvas,
      _ease(_window(0.40, 0.58)),
      const Offset(84, 34),
      (c, a) => _paintZ(c, a, 0),
    );
    _letter(
      canvas,
      _ease(_window(0.54, 0.72)),
      const Offset(120, 34),
      (c, a) => _paintZ(c, a, 36),
    );

    canvas.restore();
  }

  void _letter(
    Canvas canvas,
    double t,
    Offset center,
    void Function(Canvas canvas, double alpha) draw,
  ) {
    if (t <= 0) return;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final scale = 0.82 + 0.18 * t;
    canvas.scale(scale);
    canvas.translate(-center.dx, -center.dy + (1 - t) * 6);
    draw(canvas, t);
    canvas.restore();
  }

  Paint _stroke(double alpha) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 11
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = _ink.withValues(alpha: alpha);

  void _paintR(Canvas canvas, double alpha) {
    final path = Path()
      ..moveTo(13, 48)
      ..lineTo(13, 24)
      ..cubicTo(13, 21, 17, 20, 23, 20)
      ..cubicTo(33, 20, 39, 21, 41, 25);
    canvas.drawPath(path, _stroke(alpha));
  }

  void _paintI(Canvas canvas, double alpha) {
    canvas.drawLine(const Offset(61, 22), const Offset(61, 48), _stroke(alpha));
  }

  void _paintZ(Canvas canvas, double alpha, double dx) {
    final path = Path()
      ..moveTo(73 + dx, 20)
      ..lineTo(95 + dx, 20)
      ..lineTo(73 + dx, 48)
      ..lineTo(95 + dx, 48);
    canvas.drawPath(path, _stroke(alpha));
  }

  @override
  bool shouldRepaint(covariant _WordmarkPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// A still, fully formed wordmark for places that need the logo without the
/// launch animation (for example a future header or share card).
class RizzWordmarkStill extends StatelessWidget {
  const RizzWordmarkStill({super.key, this.width = 150});

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 69 / 150,
      child: const RizzWordmark(progress: 1),
    );
  }
}

/// Soft paper grain used by the splash; kept separate so the wordmark stays
/// crisp. It is intentionally subtle — the design is flat, not textured.
class PaperGrain extends StatelessWidget {
  const PaperGrain({super.key, this.opacity = 0.035});

  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _GrainPainter(opacity: opacity),
        size: Size.infinite,
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  const _GrainPainter({required this.opacity});

  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(7);
    final paint = Paint()..color = Colors.black.withValues(alpha: opacity);
    for (var i = 0; i < 900; i++) {
      final dx = random.nextDouble() * size.width;
      final dy = random.nextDouble() * size.height;
      canvas.drawCircle(Offset(dx, dy), random.nextDouble() * 0.7, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GrainPainter oldDelegate) =>
      oldDelegate.opacity != opacity;
}
