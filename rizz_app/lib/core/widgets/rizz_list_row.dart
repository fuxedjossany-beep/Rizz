import 'package:flutter/material.dart';

import '../theme/rizz_colors.dart';

/// A calm, typography-led row for menus and settings.
///
/// Deliberately icon-free: repetitive icon tiles add visual noise without
/// helping comprehension. A single chevron marks navigable rows.
class RizzListRow extends StatelessWidget {
  const RizzListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showChevron = true,
    this.danger = false,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null
        ? RizzColors.mutedLight
        : danger
        ? RizzColors.danger
        : RizzColors.ink;
    final navigable = onTap != null && showChevron;
    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.1,
                          color: color,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 10), trailing!],
                if (navigable) ...[
                  const SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: danger ? RizzColors.danger : RizzColors.mutedLight,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Groups [RizzListRow]s into one rounded surface with hairline dividers.
class RizzMenuGroup extends StatelessWidget {
  const RizzMenuGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RizzColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var index = 0; index < children.length; index++) ...[
            if (index > 0) const Divider(height: 1, indent: 16, endIndent: 16),
            children[index],
          ],
        ],
      ),
    );
  }
}
