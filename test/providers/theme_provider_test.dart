import 'package:deskconn_mobile_app/providers/theme_provider.dart';
import 'package:deskconn_mobile_app/theme/app_theme.dart';
import 'package:deskconn_mobile_app/widgets/theme_toggle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('a new install starts on System Default and saves nothing', () async {
    SharedPreferences.setMockInitialValues({});

    expect(await ThemeProvider.loadSavedMode(), ThemeMode.system);
    expect((await SharedPreferences.getInstance()).getString('theme_mode'), isNull);
  });

  test('a chosen theme is saved and loaded back', () async {
    SharedPreferences.setMockInitialValues({});

    await ThemeProvider().setTheme(ThemeMode.dark);
    expect(await ThemeProvider.loadSavedMode(), ThemeMode.dark);
  });

  test('an unknown saved value falls back to System Default', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'sepia'});

    expect(await ThemeProvider.loadSavedMode(), ThemeMode.system);
  });

  testWidgets('under System Default the toggle switches away from the theme on screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final provider = ThemeProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: Consumer<ThemeProvider>(
          builder: (context, theme, _) => MaterialApp(
            theme: DeskconnTheme.light(),
            darkTheme: DeskconnTheme.dark(),
            themeMode: theme.mode,
            home: const Scaffold(body: ThemeToggleButton()),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.light_mode), findsOneWidget);

    await tester.tap(find.byType(ThemeToggleButton));
    await tester.pumpAndSettle();

    expect(provider.mode, ThemeMode.light);
    expect(find.byIcon(Icons.dark_mode), findsOneWidget);
  });
}
