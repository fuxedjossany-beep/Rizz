import 'package:flutter/material.dart';

import '../theme/rizz_colors.dart';

class RizzChip extends StatelessWidget {
  const RizzChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.dense = false,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final background = selected ? RizzColors.ink : RizzColors.card;
    final foreground = selected ? RizzColors.canvas : RizzColors.ink;
    return Material(
      color: background,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? RizzColors.ink : RizzColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: dense ? 12 : 16,
            vertical: dense ? 8 : 10,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: foreground),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: dense ? 11.5 : 12.5,
                  fontWeight: FontWeight.w700,
                  color: foreground,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RizzBadge extends StatelessWidget {
  const RizzBadge({
    super.key,
    required this.label,
    this.background = RizzColors.ink,
    this.foreground = RizzColors.canvas,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 9.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          height: 1,
          color: foreground,
        ),
      ),
    );
  }
}
