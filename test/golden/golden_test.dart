import 'dart:io';

import 'package:deskconn_mobile_app/core/wamp/desktop_connection_manager.dart';
import 'package:deskconn_mobile_app/providers/auth_provider.dart';
import 'package:deskconn_mobile_app/providers/session_provider.dart';
import 'package:deskconn_mobile_app/providers/theme_provider.dart';
import 'package:deskconn_mobile_app/screens/desktop_list_screen.dart';
import 'package:deskconn_mobile_app/screens/settings_screen.dart';
import 'package:deskconn_mobile_app/screens/sign_in_screen.dart';
import 'package:deskconn_mobile_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Golden screenshots of the component gallery and key screens, in both themes. A change that
/// alters how any of them looks fails here with an image of the difference.
///
/// The images are rendered on Linux, as CI checks them; macOS draws text and edges a percent or
/// two differently, so these tests are skipped elsewhere. After an intended visual change, update
/// the images with `make goldens` (needs Docker running).
const _phone = Size(400, 860);

final _skipOffLinux = !Platform.isLinux;

final _themes = {'light': DeskconnTheme.light, 'dark': DeskconnTheme.dark};

Future<void> _pump(WidgetTester tester, ThemeData theme, Widget home, {Size size = _phone}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: MaterialApp(debugShowCheckedModeBanner: false, theme: theme, home: home),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    // No network plugin in tests: report Wi-Fi, so every screen renders as it does online.
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (_) async => ['wifi'],
    );
    messenger.setMockStreamHandler(
      const EventChannel('dev.fluttercommunity.plus/connectivity_status'),
      MockStreamHandler.inline(onListen: (_, events) => events.success(['wifi'])),
    );
    // Created outside any one test: its periodic timer is app-wide.
    DesktopConnectionManager();
  });

  for (final MapEntry(key: name, value: theme) in _themes.entries) {
    testWidgets('component gallery, $name', (tester) async {
      await _pump(tester, theme(), const _Gallery(), size: const Size(400, 1100));
      await expectLater(find.byType(_Gallery), matchesGoldenFile('goldens/gallery_$name.png'));
    }, skip: _skipOffLinux);

    testWidgets('sign-in screen, $name', (tester) async {
      await _pump(tester, theme(), const SignInScreen());
      await expectLater(find.byType(SignInScreen), matchesGoldenFile('goldens/sign_in_$name.png'));
    }, skip: _skipOffLinux);

    testWidgets('settings screen, $name', (tester) async {
      await _pump(tester, theme(), const SettingsScreen());
      await expectLater(find.byType(SettingsScreen), matchesGoldenFile('goldens/settings_$name.png'));
    }, skip: _skipOffLinux);

    testWidgets('machines home, no machines, $name', (tester) async {
      await _pump(tester, theme(), const DesktopListScreen());
      await expectLater(find.byType(DesktopListScreen), matchesGoldenFile('goldens/machines_home_$name.png'));
    }, skip: _skipOffLinux);
  }
}

/// Every themed component on one screen, so a theme change shows up in one picture.
class _Gallery extends StatelessWidget {
  const _Gallery();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gallery'),
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.settings))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Headline', style: text.headlineSmall),
          Text('Body text for reading', style: text.bodyMedium),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: () {}, child: const Text('Elevated')),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              FilledButton(onPressed: () {}, child: const Text('Filled')),
              OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
              TextButton(onPressed: () {}, child: const Text('Text')),
              const FilledButton(onPressed: null, child: Text('Disabled')),
            ],
          ),
          const SizedBox(height: 16),
          const TextField(
            decoration: InputDecoration(labelText: 'Label', hintText: 'Hint'),
          ),
          const SizedBox(height: 8),
          const TextField(
            decoration: InputDecoration(labelText: 'With error', errorText: 'Something is wrong'),
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(leading: Icon(Icons.computer), title: Text('Card title'), subtitle: Text('Subtitle')),
          ),
          const Divider(),
          Row(
            children: [
              Switch(value: true, onChanged: (_) {}),
              Switch(value: false, onChanged: (_) {}),
              Checkbox(value: true, onChanged: (_) {}),
              const Chip(label: Text('Chip')),
            ],
          ),
          const SizedBox(height: 16),
          const LinearProgressIndicator(value: 0.6),
          const SizedBox(height: 16),
          AlertDialog(
            title: const Text('Dialog title'),
            content: const Text('Dialog content explains the choice.'),
            actions: [
              TextButton(onPressed: () {}, child: const Text('Cancel')),
              FilledButton(onPressed: () {}, child: const Text('OK')),
            ],
          ),
          const SizedBox(height: 16),
          Material(
            color: Theme.of(context).snackBarTheme.backgroundColor,
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text('Snack bar message', style: Theme.of(context).snackBarTheme.contentTextStyle),
            ),
          ),
        ],
      ),
    );
  }
}
