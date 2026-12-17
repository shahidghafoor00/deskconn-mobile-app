import 'package:deskconn_mobile_app/core/wamp/machine_switcher.dart';
import 'package:deskconn_mobile_app/screens/settings_screen.dart';
import 'package:deskconn_mobile_app/theme/system_ui.dart';
import 'package:deskconn_mobile_app/widgets/desktop_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The home screen after sign-in when no machine opens by itself: the same [MachinesTab] a desktop
/// shows, on the default wallpaper. With no machines, the grid says so in the middle of the screen.
class DesktopListScreen extends StatelessWidget {
  const DesktopListScreen({super.key});

  /// Room left below a message for the Machines / Apps / Settings bar.
  static const _tabBarClearance = 64.0;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: DeskconnSystemUi.darkScreen,
      child: Scaffold(
        body: Stack(
          children: [
            const Positioned.fill(child: DefaultWallpaper()),
            MachinesTab(
              home: true,
              // No desktop is open yet, so there are no apps to show. The message floats above the
              // tab bar, which is part of the page here, so it never covers the tabs.
              onApps: () => ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: const Text('Open a machine to see its apps'),
                    behavior: SnackBarBehavior.floating,
                    margin: EdgeInsets.fromLTRB(16, 0, 16, _tabBarClearance + MediaQuery.viewPaddingOf(context).bottom),
                  ),
                ),
              onSettings: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
            ),
          ],
        ),
      ),
    );
  }
}
