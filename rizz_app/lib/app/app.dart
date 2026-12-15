import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/rizz_theme.dart';
import 'app_router.dart';

class RizzApp extends ConsumerWidget {
  const RizzApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'RIZZ Store',
      debugShowCheckedModeBanner: false,
      theme: RizzTheme.light,
      routerConfig: router,
      locale: const Locale('pt', 'AO'),
      supportedLocales: const [
        Locale('pt', 'AO'),
        Locale('pt', 'PT'),
        Locale('pt'),
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        return MediaQuery.withClampedTextScaling(
          minScaleFactor: 0.9,
          maxScaleFactor: 1.25,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
