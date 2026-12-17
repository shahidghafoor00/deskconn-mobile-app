import 'package:deskconn_mobile_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

void main() {
  for (final theme in [DeskconnTheme.light(), DeskconnTheme.dark()]) {
    final name = theme.brightness.name;
    final scheme = theme.colorScheme;

    test('$name: the main button stands out from the page', () {
      final background = theme.elevatedButtonTheme.style!.backgroundColor!.resolve({})!;
      expect(_contrast(background, theme.scaffoldBackgroundColor), greaterThan(3));
    });

    test('$name: snack bar text reads on both normal and error snack bars', () {
      final text = theme.snackBarTheme.contentTextStyle!.color!;
      expect(_contrast(text, theme.snackBarTheme.backgroundColor!), greaterThanOrEqualTo(4.5));
      expect(_contrast(text, scheme.error), greaterThanOrEqualTo(3));
    });

    test('$name: filled buttons leave their colours to Material, so tonal buttons stay tonal', () {
      final style = theme.filledButtonTheme.style!;
      expect(style.backgroundColor, isNull);
      expect(style.foregroundColor, isNull);
    });
  }
}
