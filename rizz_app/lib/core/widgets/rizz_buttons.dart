import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/rizz_colors.dart';
import '../theme/rizz_theme.dart';

enum RizzButtonVariant { primary, dark, secondary, ghost }

class RizzButton extends StatelessWidget {
  const RizzButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.variant = RizzButtonVariant.primary,
    this.expand = true,
    this.height = 54,
    this.fontSize = 15,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool loading;
  final RizzButtonVariant variant;
  final bool expand;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null || loading;
    final (background, foreground, border) = switch (variant) {
      RizzButtonVariant.primary => (
        RizzColors.orange,
        RizzColors.ink,
        Colors.transparent,
      ),
      RizzButtonVariant.dark => (
        RizzColors.ink,
        RizzColors.canvas,
        Colors.transparent,
      ),
      RizzButtonVariant.secondary => (
        RizzColors.card,
        RizzColors.ink,
        RizzColors.line,
      ),
      RizzButtonVariant.ghost => (
        Colors.transparent,
        RizzColors.ink,
        Colors.transparent,
      ),
    };

    // Disabled buttons must look disabled — not just ignore taps.
    final resolvedBackground = enabled ? background : RizzColors.sand;
    final resolvedForeground = enabled ? foreground : RizzColors.mutedLight;
    final resolvedBorder = enabled ? border : Colors.transparent;

    final content = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              color: resolvedForeground,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: resolvedForeground),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: fontSize,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.1,
                    color: resolvedForeground,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 18, color: resolvedForeground),
              ],
            ],
          );

    final button = Semantics(
      button: true,
      enabled: enabled && !loading,
      label: label,
      child: SizedBox(
        height: height,
        width: expand ? double.infinity : null,
        child: Material(
          color: resolvedBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RizzRadii.button),
            side: resolvedBorder == Colors.transparent
                ? BorderSide.none
                : BorderSide(color: resolvedBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: loading ? null : onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Center(child: content),
            ),
          ),
        ),
      ),
    );

    return button;
  }
}

class RizzIconButton extends StatelessWidget {
  const RizzIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 44,
    this.iconSize = 20,
    this.background = RizzColors.card,
    this.foreground = RizzColors.ink,
    this.border = RizzColors.line,
    this.badge = false,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final double iconSize;
  final Color background;
  final Color foreground;
  final Color border;
  final bool badge;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final visual = SizedBox(
      width: size,
      height: size,
      child: Material(
        color: background,
        shape: CircleBorder(side: BorderSide(color: border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                icon,
                size: iconSize,
                color: enabled ? foreground : RizzColors.mutedLight,
              ),
              if (badge)
                Positioned(
                  top: size * 0.24,
                  right: size * 0.24,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: RizzColors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    // Keep the visual size, but never ship a tap target below 44×44.
    final target = math.max(size, 44.0);
    final button = Semantics(
      button: true,
      enabled: enabled,
      label: tooltip,
      child: SizedBox(
        width: target,
        height: target,
        child: Center(child: visual),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
