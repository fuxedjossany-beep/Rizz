import 'package:flutter/material.dart';

import '../../core/theme/rizz_colors.dart';

class SellerBottomNav extends StatelessWidget {
  const SellerBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.badgeCount = 0,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final int badgeCount;

  static const _items = <({IconData icon, IconData activeIcon, String label})>[
    (
      icon: Icons.space_dashboard_outlined,
      activeIcon: Icons.space_dashboard_rounded,
      label: 'Resumo',
    ),
    (
      icon: Icons.inventory_2_outlined,
      activeIcon: Icons.inventory_2_rounded,
      label: 'Produtos',
    ),
    (
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long_rounded,
      label: 'Pedidos',
    ),
    (
      icon: Icons.storefront_outlined,
      activeIcon: Icons.storefront_rounded,
      label: 'Loja',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: RizzColors.surface,
        border: Border(top: BorderSide(color: RizzColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var index = 0; index < _items.length; index++)
                Expanded(
                  child: _SellerNavItem(
                    item: _items[index],
                    selected: currentIndex == index,
                    badge: index == 2 ? badgeCount : 0,
                    onTap: () => onTap(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SellerNavItem extends StatelessWidget {
  const _SellerNavItem({
    required this.item,
    required this.selected,
    required this.badge,
    required this.onTap,
  });

  final ({IconData icon, IconData activeIcon, String label}) item;
  final bool selected;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? RizzColors.ink : RizzColors.muted;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        splashColor: RizzColors.ink.withValues(alpha: 0.04),
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: selected ? 44 : 32,
                  height: 28,
                  decoration: BoxDecoration(
                    color: selected ? RizzColors.sand : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Icon(
                    selected ? item.activeIcon : item.icon,
                    size: 19,
                    color: selected ? RizzColors.ink : color,
                  ),
                ),
                if (badge > 0)
                  Positioned(
                    top: -3,
                    right: -4,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 15),
                      height: 15,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: RizzColors.ink,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: RizzColors.surface,
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        badge > 9 ? '9+' : '$badge',
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          height: 1,
                          color: RizzColors.canvas,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              item.label,
              maxLines: 1,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 9.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                letterSpacing: -0.1,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
