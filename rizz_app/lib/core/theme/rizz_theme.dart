import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'rizz_colors.dart';

abstract final class RizzRadii {
  static const card = 20.0;
  static const panel = 24.0;
  static const button = 16.0;
  static const pill = 999.0;
}

abstract final class RizzTheme {
  static ThemeData get light {
    const scheme = ColorScheme.light(
      primary: RizzColors.ink,
      onPrimary: RizzColors.canvas,
      primaryContainer: RizzColors.orangeSoft,
      onPrimaryContainer: RizzColors.ink,
      secondary: RizzColors.green,
      onSecondary: RizzColors.white,
      secondaryContainer: RizzColors.greenSoft,
      onSecondaryContainer: RizzColors.green,
      surface: RizzColors.card,
      onSurface: RizzColors.ink,
      error: RizzColors.danger,
      onError: RizzColors.white,
      outline: RizzColors.line,
      outlineVariant: RizzColors.sand,
      surfaceContainerHighest: RizzColors.sand,
      surfaceContainer: RizzColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: RizzColors.canvas,
      fontFamily: 'Manrope',
      splashFactory: InkSparkle.splashFactory,
      textTheme: _textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: RizzColors.ink,
        titleTextStyle: TextStyle(
          fontFamily: 'Sora',
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
          color: RizzColors.ink,
        ),
        iconTheme: IconThemeData(color: RizzColors.ink, size: 22),
      ),
      dividerTheme: const DividerThemeData(
        color: RizzColors.line,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: RizzColors.card,
        hintStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: RizzColors.mutedLight,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RizzRadii.button),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RizzRadii.button),
          borderSide: const BorderSide(color: RizzColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RizzRadii.button),
          borderSide: const BorderSide(color: RizzColors.ink, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RizzRadii.button),
          borderSide: const BorderSide(color: RizzColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(RizzRadii.button),
          borderSide: const BorderSide(color: RizzColors.danger, width: 1.4),
        ),
        errorStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: RizzColors.danger,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? RizzColors.canvas
              : RizzColors.card,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? RizzColors.ink
              : RizzColors.sand,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : RizzColors.line,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? RizzColors.ink
              : Colors.transparent,
        ),
        checkColor: const WidgetStatePropertyAll(RizzColors.canvas),
        side: const BorderSide(color: RizzColors.ink, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: RizzColors.orange,
          foregroundColor: RizzColors.ink,
          disabledBackgroundColor: RizzColors.sand,
          disabledForegroundColor: RizzColors.mutedLight,
          minimumSize: const Size.fromHeight(54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RizzRadii.button),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: RizzColors.ink,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: RizzColors.line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RizzRadii.button),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: RizzColors.ink,
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: RizzColors.card,
        selectedColor: RizzColors.ink,
        disabledColor: RizzColors.sand,
        labelStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: RizzColors.ink,
        ),
        secondaryLabelStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: RizzColors.canvas,
        ),
        side: const BorderSide(color: RizzColors.line),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: RizzColors.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: RizzColors.surface,
        modalBarrierColor: Color(0x66000000),
        showDragHandle: true,
        dragHandleColor: RizzColors.line,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: RizzColors.ink,
        contentTextStyle: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: RizzColors.canvas,
        ),
        actionTextColor: RizzColors.canvas,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: RizzColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }

  static const TextTheme _textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: 'Sora',
      fontSize: 44,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.8,
      height: 1.02,
      color: RizzColors.ink,
    ),
    displayMedium: TextStyle(
      fontFamily: 'Sora',
      fontSize: 36,
      fontWeight: FontWeight.w800,
      letterSpacing: -1.4,
      height: 1.04,
      color: RizzColors.ink,
    ),
    displaySmall: TextStyle(
      fontFamily: 'Sora',
      fontSize: 30,
      fontWeight: FontWeight.w800,
      letterSpacing: -1,
      height: 1.08,
      color: RizzColors.ink,
    ),
    headlineLarge: TextStyle(
      fontFamily: 'Sora',
      fontSize: 28,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.8,
      height: 1.12,
      color: RizzColors.ink,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'Sora',
      fontSize: 24,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.6,
      height: 1.15,
      color: RizzColors.ink,
    ),
    headlineSmall: TextStyle(
      fontFamily: 'Sora',
      fontSize: 20,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.4,
      height: 1.2,
      color: RizzColors.ink,
    ),
    titleLarge: TextStyle(
      fontFamily: 'Sora',
      fontSize: 18,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      height: 1.25,
      color: RizzColors.ink,
    ),
    titleMedium: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 15.5,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.1,
      height: 1.3,
      color: RizzColors.ink,
    ),
    titleSmall: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 13.5,
      fontWeight: FontWeight.w800,
      height: 1.3,
      color: RizzColors.ink,
    ),
    bodyLarge: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 15,
      fontWeight: FontWeight.w500,
      height: 1.45,
      color: RizzColors.ink,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 13.5,
      fontWeight: FontWeight.w500,
      height: 1.42,
      color: RizzColors.ink,
    ),
    bodySmall: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.38,
      color: RizzColors.muted,
    ),
    labelLarge: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 14,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.1,
      color: RizzColors.ink,
    ),
    labelMedium: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.2,
      color: RizzColors.ink,
    ),
    labelSmall: TextStyle(
      fontFamily: 'Manrope',
      fontSize: 10.5,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.9,
      color: RizzColors.muted,
    ),
  );
}
