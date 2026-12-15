import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/product.dart';
import '../../state/providers.dart';
import '../theme/rizz_colors.dart';
import '../utils/formatters.dart';
import 'rizz_chip.dart';
import 'rizz_image.dart';

class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({
    super.key,
    required this.productId,
    this.size = 34,
    this.onImage = true,
    this.announce = false,
  });

  final String productId;
  final double size;
  final bool onImage;
  final bool announce;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(favoritesProvider).contains(productId);
    return Semantics(
      button: true,
      label: isFavorite ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
      child: Material(
        color: onImage ? RizzColors.card : Colors.transparent,
        shape: CircleBorder(
          side: BorderSide(
            color: onImage ? RizzColors.line : Colors.transparent,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            final added = ref
                .read(favoritesProvider.notifier)
                .toggle(productId);
            if (announce && context.mounted) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      added
                          ? 'Guardado nos teus favoritos.'
                          : 'Removido dos favoritos.',
                    ),
                    duration: const Duration(milliseconds: 1600),
                  ),
                );
            }
          },
          child: SizedBox(
            width: size,
            height: size,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                key: ValueKey(isFavorite),
                size: size * 0.52,
                color: RizzColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ProductCard extends ConsumerWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.width,
    this.onTap,
    this.showStore = false,
    this.showFavorite = true,
    this.imagePadding = 12,
  });

  final Product product;
  final double? width;
  final VoidCallback? onTap;
  final bool showStore;
  final bool showFavorite;
  final double imagePadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(catalogProvider).storeById(product.storeId);
    final storeLine =
        showStore &&
        product.brand.trim().toLowerCase() != store.name.trim().toLowerCase();
    final card = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: RizzColors.imageBg,
              borderRadius: BorderRadius.circular(20),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.all(imagePadding),
                    child: RizzImage(
                      product.image,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      errorIconSize: 24,
                    ),
                  ),
                ),
                if (product.badge.isNotEmpty)
                  Positioned(
                    left: 10,
                    top: 10,
                    child: RizzBadge(
                      label: product.badge,
                      background: product.badge == 'Exclusivo'
                          ? RizzColors.green
                          : RizzColors.ink,
                      foreground: RizzColors.canvas,
                    ),
                  ),
                if (product.hasDiscount)
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: RizzBadge(
                      label: '-${product.discountPercent}%',
                      background: RizzColors.ink,
                      foreground: RizzColors.canvas,
                    ),
                  ),
                if (showFavorite)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: FavoriteButton(productId: product.id),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          product.brand.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            color: RizzColors.muted,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          product.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: RizzColors.ink,
            height: 1.2,
            letterSpacing: -0.15,
          ),
        ),
        if (storeLine) ...[
          const SizedBox(height: 2),
          Text(
            store.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: RizzColors.muted,
            ),
          ),
        ],
        const SizedBox(height: 5),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                formatKz(product.price),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                  color: RizzColors.ink,
                  height: 1.1,
                ),
              ),
            ),
            if (product.hasDiscount) ...[
              const SizedBox(width: 6),
              Text(
                formatKz(product.compareAtPrice),
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: RizzColors.mutedLight,
                  decoration: TextDecoration.lineThrough,
                  height: 1.1,
                ),
              ),
            ],
          ],
        ),
      ],
    );

    final content = InkWell(
      onTap: onTap ?? () => context.push('/product/${product.id}'),
      borderRadius: BorderRadius.circular(20),
      child: card,
    );

    return width == null ? content : SizedBox(width: width, child: content);
  }
}
