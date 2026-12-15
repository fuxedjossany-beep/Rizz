import 'package:flutter/material.dart';

import '../theme/rizz_colors.dart';

class RizzMark extends StatelessWidget {
  const RizzMark({super.key, this.size = 38, this.dark = true});

  final double size;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final background = dark ? RizzColors.ink : RizzColors.canvas;
    final foreground = dark ? RizzColors.canvas : RizzColors.ink;
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(size * 0.26),
        ),
        child: Stack(
          children: [
            Center(
              child: Text(
                'R',
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: size * 0.56,
                  fontWeight: FontWeight.w800,
                  height: 1,
                  letterSpacing: -1,
                  color: foreground,
                ),
              ),
            ),
            Positioned(
              right: size * 0.13,
              bottom: size * 0.15,
              child: Transform.rotate(
                angle: -0.6,
                child: Container(
                  width: size * 0.2,
                  height: size * 0.055,
                  decoration: BoxDecoration(
                    color: RizzColors.orange,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RizzLogo extends StatelessWidget {
  const RizzLogo({
    super.key,
    this.size = 36,
    this.light = false,
    this.showTagline = true,
  });

  final double size;
  final bool light;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final color = light ? RizzColors.canvas : RizzColors.ink;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RizzMark(size: size, dark: !light),
        SizedBox(width: size * 0.22),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'RIZZ',
              style: TextStyle(
                fontFamily: 'Sora',
                fontSize: size * 0.55,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
                height: 1,
                color: color,
              ),
            ),
            if (showTagline) ...[
              const SizedBox(height: 2),
              Text(
                'STORE',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: size * 0.16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                  height: 1,
                  color: light
                      ? RizzColors.canvas.withValues(alpha: 0.6)
                      : RizzColors.muted,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
