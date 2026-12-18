import 'package:deskconn_mobile_app/core/wamp/machine_switcher.dart';
import 'package:deskconn_mobile_app/theme/system_ui.dart';
import 'package:deskconn_mobile_app/widgets/desktop_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The home screen after sign-in when no machine opens by itself: the same [MachinesTab] a desktop
/// shows, on the default wallpaper. With no machines, the grid says so in the middle of the screen.
/// Settings opens inside the tabs, as in a desktop, so the bar stays.
class DesktopListScreen extends StatefulWidget {
  const DesktopListScreen({super.key});

  @override
  State<DesktopListScreen> createState() => _DesktopListScreenState();
}

class _DesktopListScreenState extends State<DesktopListScreen> {
  /// Room left below a message for the Machines / Apps / Settings bar.
  static const _tabBarClearance = 72.0;

  bool _showSettings = false;

  void _showApps() {
    // No desktop is open yet, so there are no apps to show. The message floats above the tab bar,
    // which is part of the page here, so it never covers the tabs.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Open a machine to see its apps'),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(16, 0, 16, _tabBarClearance + MediaQuery.viewPaddingOf(context).bottom),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_showSettings,
      // Back from Settings returns to the machines, as in a desktop.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _showSettings = false);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: DeskconnSystemUi.darkScreen,
        child: Scaffold(
          body: Stack(
            children: [
              const Positioned.fill(child: DefaultWallpaper()),
              MachinesTab(
                home: true,
                showSettings: _showSettings,
                onMachines: () => setState(() => _showSettings = false),
                onApps: _showApps,
                onSettings: () => setState(() => _showSettings = true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
