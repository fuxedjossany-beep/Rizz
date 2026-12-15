import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/store.dart';
import '../theme/rizz_colors.dart';
import '../utils/formatters.dart';
import 'empty_state.dart';
import 'rizz_image.dart';

class StoreCard extends StatelessWidget {
  const StoreCard({super.key, required this.store, this.width = 264});

  final Store store;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 148,
      child: Material(
        color: RizzColors.imageBg,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/store/${store.id}'),
          child: Stack(
            fit: StackFit.expand,
            children: [
              RizzImage(
                store.coverAsset,
                fit: BoxFit.cover,
                errorColor: colorFromHex(store.colorHex).withValues(alpha: 0.3),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x11000000), Color(0xCC0C1310)],
                    stops: [0.2, 1],
                  ),
                ),
              ),
              Positioned(
                left: 14,
                right: 14,
                bottom: 14,
                child: Row(
                  children: [
                    StoreAvatar(
                      initials: store.initials,
                      color: colorFromHex(store.colorHex),
                      size: 38,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  store.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: 'Sora',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: RizzColors.canvas,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ),
                              if (store.verified) ...[
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 13,
                                  color: RizzColors.canvas,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${store.rating.toStringAsFixed(1)} · ${store.followers} seguidores',
                            style: const TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: RizzColors.canvas,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_outward_rounded,
                      size: 18,
                      color: RizzColors.canvas,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
