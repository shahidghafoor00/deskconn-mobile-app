import 'package:deskconn_mobile_app/theme/colors.dart';
import 'package:deskconn_mobile_app/theme/editor_colors.dart';
import 'package:deskconn_mobile_app/theme/page_transitions.dart';
import 'package:deskconn_mobile_app/theme/system_ui.dart';
import 'package:flutter/material.dart';

/// The app's light and dark themes. Both come from one builder, [_build], fed with each theme's
/// colour scheme and palette, so every component is styled once and only the colours differ.
class DeskconnTheme {
  const DeskconnTheme._();

  static ThemeData light() => _build(_lightScheme, DeskconnPalette.light, DeskconnEditorTheme.light);

  static ThemeData dark() => _build(_darkScheme, DeskconnPalette.dark, DeskconnEditorTheme.dark);

  static const _lightScheme = ColorScheme.light(
    primary: DeskconnColors.primary,
    onPrimary: DeskconnColors.onPrimary,
    secondary: DeskconnColors.secondary,
    onSecondary: DeskconnColors.onPrimary,
    surface: DeskconnColors.surface,
    onSurface: DeskconnColors.text,
    error: Color(0xFFD32F2F),
    outline: DeskconnColors.border,
    outlineVariant: DeskconnColors.cardBorder,
    surfaceContainerHighest: DeskconnColors.surfaceTint,
    inverseSurface: DeskconnColors.heading,
    onInverseSurface: DeskconnColors.onPrimary,
  );

  static const _darkScheme = ColorScheme.dark(
    primary: DeskconnColors.darkOnSurface,
    onPrimary: DeskconnColors.darkBackground,
    secondary: DeskconnColors.secondary,
    onSecondary: DeskconnColors.onPrimary,
    surface: DeskconnColors.darkSurface,
    onSurface: DeskconnColors.darkOnSurface,
    error: Color(0xFFE57373),
    outline: DeskconnColors.darkBorder,
    outlineVariant: DeskconnColors.darkBorder,
    surfaceContainerHighest: DeskconnColors.darkSurfaceTint,
    // Snack bars use the inverse of the theme: light with dark text here. Dark text also reads on
    // the error red that error messages put behind it.
    inverseSurface: DeskconnColors.darkOnSurface,
    onInverseSurface: DeskconnColors.darkBackground,
  );

  /// Corner rounding, shared by every component so the app reads as one set.
  static const _radiusSmall = 12.0;
  static const _radiusLarge = 20.0;

  static ThemeData _build(ColorScheme scheme, DeskconnPalette palette, DeskconnEditorTheme editor) {
    final isDark = scheme.brightness == Brightness.dark;
    final baseText = (isDark ? ThemeData.dark() : ThemeData.light()).textTheme;
    final small = BorderRadius.circular(_radiusSmall);
    final large = BorderRadius.circular(_radiusLarge);
    const buttonText = TextStyle(fontWeight: FontWeight.w700);

    OutlineInputBorder inputBorder(Color color) => OutlineInputBorder(
      borderRadius: small,
      borderSide: BorderSide(color: color),
    );

    return ThemeData(
      useMaterial3: true,
      pageTransitionsTheme: deskconnPageTransitions,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.background,
      cardColor: palette.surface,
      dividerColor: palette.cardBorder,
      disabledColor: palette.subtle.withValues(alpha: 0.45),
      textTheme: baseText.apply(bodyColor: palette.text, displayColor: palette.heading),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.heading,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: DeskconnSystemUi.overlayStyle(scheme.brightness),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.cardBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        border: inputBorder(palette.border),
        enabledBorder: inputBorder(palette.border),
        focusedBorder: inputBorder(scheme.primary),
        errorBorder: inputBorder(scheme.error),
        focusedErrorBorder: inputBorder(scheme.error),
        labelStyle: TextStyle(color: palette.muted),
        hintStyle: TextStyle(color: palette.subtle),
      ),
      // The main call to action: full width.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: small),
          elevation: 0,
          textStyle: buttonText,
        ),
      ),
      // Inline buttons (dialogs, rows): sized to their label. Colours are left to Material, which
      // gives filled buttons the primary colour and keeps tonal buttons tonal.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: small),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: palette.border),
          shape: RoundedRectangleBorder(borderRadius: small),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: scheme.primary)),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: large),
        titleTextStyle: baseText.titleLarge?.copyWith(color: palette.heading, fontWeight: FontWeight.w600),
        contentTextStyle: baseText.bodyMedium?.copyWith(color: palette.text),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: palette.border,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(_radiusLarge))),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: small,
          side: BorderSide(color: palette.border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: baseText.bodyMedium?.copyWith(color: scheme.onInverseSurface),
        actionTextColor: scheme.onInverseSurface,
      ),
      drawerTheme: DrawerThemeData(backgroundColor: palette.surface),
      extensions: [palette, editor],
    );
  }
}
