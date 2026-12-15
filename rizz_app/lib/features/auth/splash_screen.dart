import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../state/auth.dart';
import 'splash_art.dart';

/// Light launch screen: paper with topographic lines, then the "r" appears
/// alone before the rest of the wordmark forms. It waits for the animation to
/// land, then routes by the saved session.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();
    _timer = Timer(const Duration(milliseconds: 2750), _advance);
  }

  void _advance() {
    if (!mounted) return;
    final auth = ref.read(authProvider);
    final session = auth.session;
    if (session != null) {
      if (session.activeMode == AppMode.vendedor && !session.canSell) {
        ref.read(authProvider.notifier).switchMode(AppMode.comprador);
      }
      context.go(ref.read(authProvider).homeLocation);
    } else if (auth.guest) {
      context.go('/');
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F8F4),
      body: Stack(
        children: [
          const Positioned.fill(child: SplashBackdrop()),
          const Positioned.fill(child: PaperGrain(opacity: 0.018)),
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final t = Curves.easeOut.transform(_controller.value);
                return Opacity(
                  opacity: 0.75 + 0.25 * t,
                  child: Transform.scale(
                    scale: 0.97 + 0.03 * t,
                    child: RizzWordmark(progress: _controller.value),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
