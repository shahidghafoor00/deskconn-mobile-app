import 'dart:ui' as ui;

import 'package:deskconn_mobile_app/core/responsive.dart';
import 'package:deskconn_mobile_app/providers/session_provider.dart';
import 'package:deskconn_mobile_app/screens/access_management_screen.dart';
import 'package:deskconn_mobile_app/screens/settings_screen.dart';
import 'package:deskconn_mobile_app/theme/overlay.dart';
import 'package:deskconn_mobile_app/theme/page_transitions.dart';
import 'package:deskconn_mobile_app/theme/system_ui.dart';
import 'package:deskconn_mobile_app/widgets/desktop_nav_bar.dart';
import 'package:deskconn_mobile_app/widgets/machine_grid.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Opens the Machines tab over the open desktop. Each callback gets the tab's own route context,
/// for closing the tab before acting.
Future<void> switchMachine(
  BuildContext context, {
  String? currentRealm,
  required void Function(BuildContext routeContext) onApps,
  required void Function(BuildContext routeContext) onSettings,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  if (isDesktopLayout(context)) {
    return navigator.push<void>(MaterialPageRoute(builder: (_) => MachinesScreen(currentRealm: currentRealm)));
  }

  return navigator.push<void>(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: DeskconnOverlay.barrier,
      transitionDuration: const Duration(milliseconds: 250),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (routeContext, animation, _) => MachinesTab(
        currentRealm: currentRealm,
        animation: animation,
        blurBackground: true,
        onMachines: () => Navigator.pop(routeContext),
        onApps: () => onApps(routeContext),
        onSettings: () => onSettings(routeContext),
      ),
      transitionsBuilder: (_, _, _, child) => child,
    ),
  );
}

/// The Machines tab: the machines on the wallpaper with the Machines / Apps / Settings bar below.
/// One widget for both places it appears, over an open desktop and as the home screen after
/// sign-in, so the two always look and behave the same; only the callbacks differ.
class MachinesTab extends StatelessWidget {
  final String? currentRealm;

  /// The home screen: nothing underneath to close back to.
  final bool home;

  /// Fades the machines in while the bar stays put.
  final Animation<double>? animation;

  /// Blurs whatever is behind, such as the open desktop.
  final bool blurBackground;

  /// Shows Settings in place of the machines, keeping the bar, as a desktop's Settings tab does.
  final bool showSettings;

  final VoidCallback? onMachines;
  final VoidCallback onApps;
  final VoidCallback onSettings;

  const MachinesTab({
    super.key,
    this.currentRealm,
    this.home = false,
    this.animation,
    this.blurBackground = false,
    this.showSettings = false,
    this.onMachines,
    required this.onApps,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    Widget machines = MachinesScreen(currentRealm: currentRealm, overlay: true, home: home);
    if (blurBackground) {
      machines = BackdropFilter(filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16), child: machines);
    }
    final fade = animation;
    if (fade != null) machines = pageFadeTransition(fade, machines, context: context);

    return Column(
      children: [
        Expanded(
          child: ClipRect(
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              // Settings is built only while shown; the machines stay underneath, so they keep
              // their state when the user comes back.
              child: IndexedStack(
                index: showSettings ? 1 : 0,
                children: [machines, if (showSettings) const SettingsScreen()],
              ),
            ),
          ),
        ),
        DesktopNavBar(
          machinesSelected: !showSettings,
          settingsSelected: showSettings,
          onMachineTap: onMachines ?? () {},
          onWindowsTap: onApps,
          onSettingsTap: onSettings,
        ),
      ],
    );
  }
}

class MachinesScreen extends StatelessWidget {
  final String? currentRealm;
  final bool overlay;

  /// Shown as the app's home screen after sign-in rather than over an open desktop: there is
  /// nothing underneath to close back to.
  final bool home;

  const MachinesScreen({super.key, this.currentRealm, this.overlay = false, this.home = false});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final screen = Scaffold(
      backgroundColor: overlay ? Colors.transparent : null,
      appBar: AppBar(
        title: const Text('Machines'),
        backgroundColor: overlay ? Colors.transparent : null,
        foregroundColor: overlay ? DeskconnOverlay.foreground : null,
        surfaceTintColor: overlay ? Colors.transparent : null,
        scrolledUnderElevation: overlay ? 0 : null,
        systemOverlayStyle: overlay ? DeskconnSystemUi.darkScreen : null,
        actions: [
          if (context.watch<SessionProvider>().account != null)
            IconButton(
              tooltip: 'Access management',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AccessManagementScreen())),
            ),
          if (isDesktopLayout(context) && !home)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                tooltip: 'Close',
                icon: const Icon(Icons.close),
                style: IconButton.styleFrom(
                  backgroundColor: colorScheme.surfaceContainerHighest,
                  foregroundColor: colorScheme.onSurface,
                ),
              ),
            ),
        ],
      ),
      body: MachineGrid(currentRealm: currentRealm, overlay: overlay),
    );
    if (!overlay || home) return screen;

    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => Navigator.maybePop(context), child: screen);
  }
}
