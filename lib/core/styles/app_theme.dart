import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:opennutritracker/core/styles/app_palette.dart';
import 'package:opennutritracker/core/styles/dimens.dart';

/// Friendly, highly readable type. Nunito carries everything — rounded enough to
/// feel warm, calm enough to stay legible in dense lists. Heavy weights give the
/// hero numbers presence without needing a separate display face.
TextTheme appTextTheme(AppPalette p) {
  const f = 'Nunito';
  TextStyle s(double size, FontWeight w, {double spacing = 0, Color? color}) =>
      TextStyle(fontFamily: f, fontSize: size, fontWeight: w, letterSpacing: spacing, color: color ?? p.textStrong);
  return TextTheme(
    displayLarge: s(57, FontWeight.w800, spacing: -1),
    displayMedium: s(45, FontWeight.w800, spacing: -0.5),
    displaySmall: s(36, FontWeight.w800),
    headlineLarge: s(32, FontWeight.w800),
    headlineMedium: s(28, FontWeight.w700),
    headlineSmall: s(23, FontWeight.w700),
    titleLarge: s(21, FontWeight.w700),
    titleMedium: s(16, FontWeight.w700),
    titleSmall: s(14, FontWeight.w600),
    bodyLarge: s(16, FontWeight.w500),
    bodyMedium: s(14, FontWeight.w500),
    bodySmall: s(12.5, FontWeight.w500, color: p.textMuted),
    labelLarge: s(15, FontWeight.w700),
    labelMedium: s(13, FontWeight.w700),
    labelSmall: s(11.5, FontWeight.w700, color: p.textMuted),
  );
}

/// Builds the friendly-flat [ThemeData] for a palette. Component themes carry
/// the rounded shapes and flat surfaces so the look propagates app-wide; depth
/// lives in the [AppCard] widget rather than in heavy elevation here.
ThemeData buildAppTheme(AppPalette p) {
  final scheme = p.colorScheme;
  final text = appTextTheme(p);
  const pill = StadiumBorder();
  return ThemeData(
    useMaterial3: true,
    brightness: p.brightness,
    iconTheme: IconThemeData(color: p.textStrong),
    primaryIconTheme: IconThemeData(color: p.onAccent),
    textSelectionTheme: TextSelectionThemeData(cursorColor: p.accent, selectionColor: p.accent.withValues(alpha: 0.26), selectionHandleColor: p.accent),
    colorScheme: scheme,
    scaffoldBackgroundColor: p.canvas,
    textTheme: text,
    splashFactory: InkSparkle.splashFactory,
    cardTheme: CardThemeData(
      color: p.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: Dimens.borderRadiusL,
        side: BorderSide(color: p.border, width: Dimens.hairline),
      ),
      margin: EdgeInsets.zero,
    ),
    appBarTheme: AppBarThemeData(
      backgroundColor: p.canvas,
      surfaceTintColor: Colors.transparent,
      foregroundColor: p.textStrong,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.headlineSmall,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.surface,
      indicatorColor: p.accent.withValues(alpha: 0.16),
      labelTextStyle: WidgetStateProperty.resolveWith((states) => text.labelSmall?.copyWith(color: states.contains(WidgetState.selected) ? p.accent : p.textMuted)),
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(color: states.contains(WidgetState.selected) ? p.accent : p.textMuted)),
      elevation: 0,
      height: 72,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      indicatorShape: pill,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: p.accent,
      foregroundColor: p.onAccent,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(22))),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
        minimumSize: const Size(64, Dimens.minTouchTarget),
        shape: pill,
        textStyle: text.labelLarge?.copyWith(color: null),
        elevation: 0,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.accent,
        textStyle: text.labelLarge,
        shape: pill,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      labelStyle: text.bodyMedium?.copyWith(color: p.textMuted),
      hintStyle: text.bodyMedium?.copyWith(color: p.textMuted),
      prefixIconColor: p.textMuted,
      suffixIconColor: p.textMuted,
      filled: true,
      fillColor: p.surfaceMuted,
      contentPadding: const EdgeInsets.symmetric(horizontal: Dimens.spacing16, vertical: Dimens.spacing12),
      border: const OutlineInputBorder(borderRadius: Dimens.borderRadiusM, borderSide: BorderSide.none),
      enabledBorder: const OutlineInputBorder(borderRadius: Dimens.borderRadiusM, borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: Dimens.borderRadiusM,
        borderSide: BorderSide(color: p.accent, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      labelStyle: text.labelMedium?.copyWith(color: p.textStrong),
      shape: const StadiumBorder(),
      backgroundColor: p.surfaceMuted,
      side: BorderSide.none,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: Dimens.borderRadiusL),
    ),
    // An off switch's thumb and outline in the muted text colour, 3:1
    // against the card (WCAG 1.4.11); the hairline `outline` it took before
    // was about 1.2:1.
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) || states.contains(WidgetState.disabled)
            ? null
            : p.textMuted,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) || states.contains(WidgetState.disabled)
            ? null
            : p.textMuted,
      ),
    ),
    // The chosen segment in the accent with its on-colour, so the choice
    // shows without the check mark (WCAG 1.4.11); `secondaryContainer`, its
    // default, is about 1.1:1 against the rest.
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? scheme.primary : null,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? scheme.onPrimary : null,
        ),
        iconColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? scheme.onPrimary : null,
        ),
      ),
    ),
    listTileTheme: ListTileThemeData(textColor: p.textStrong, iconColor: p.textMuted, shape: const RoundedRectangleBorder(borderRadius: Dimens.borderRadiusM)),
    snackBarTheme: SnackBarThemeData(backgroundColor: scheme.inverseSurface, contentTextStyle: text.bodyMedium?.copyWith(color: scheme.onInverseSurface), actionTextColor: scheme.inversePrimary),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Dimens.radiusXL)),
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
