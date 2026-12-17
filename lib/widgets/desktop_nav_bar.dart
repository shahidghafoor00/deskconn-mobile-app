import 'package:deskconn_mobile_app/theme/overlay.dart';
import 'package:deskconn_mobile_app/theme/type_scale.dart';
import 'package:deskconn_mobile_app/widgets/nav_destination.dart';
import 'package:flutter/material.dart';

/// Machines / Apps / Settings bar at the bottom of a desktop, and of the machines home screen.
class DesktopNavBar extends StatefulWidget {
  final bool onWallpaper;
  final bool settingsSelected;
  final bool machinesSelected;
  final VoidCallback onMachineTap;
  final VoidCallback onWindowsTap;
  final VoidCallback onSettingsTap;

  const DesktopNavBar({
    super.key,
    required this.onMachineTap,
    required this.onWindowsTap,
    required this.onSettingsTap,
    this.onWallpaper = false,
    this.settingsSelected = false,
    this.machinesSelected = false,
  });

  @override
  State<DesktopNavBar> createState() => _DesktopNavBarState();
}

class _DesktopNavBarState extends State<DesktopNavBar> {
  bool _fromSystemEdge = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final background = widget.onWallpaper ? DeskconnOverlay.scrimHeavy : colorScheme.surface;
    final dividerColor = widget.onWallpaper ? DeskconnOverlay.divider : colorScheme.outlineVariant;
    final selectedColor = widget.onWallpaper ? DeskconnOverlay.foreground : colorScheme.primary;
    final unselectedColor = widget.onWallpaper
        ? DeskconnOverlay.hairline
        : colorScheme.onSurface.withValues(alpha: 0.55);

    return GestureDetector(
      onVerticalDragStart: (details) {
        final screenHeight = MediaQuery.sizeOf(context).height;
        _fromSystemEdge = details.globalPosition.dy >= screenHeight - MediaQuery.systemGestureInsetsOf(context).bottom;
      },
      onVerticalDragEnd: (details) {
        if (!_fromSystemEdge && (details.primaryVelocity ?? 0) < -300) widget.onWindowsTap();
      },
      child: Container(
        decoration: BoxDecoration(
          color: background,
          border: Border(top: BorderSide(color: dividerColor)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                _DesktopNavBarItem(
                  destination: DeskconnDestination.machines,
                  color: widget.machinesSelected ? selectedColor : unselectedColor,
                  onTap: widget.onMachineTap,
                  selected: widget.machinesSelected,
                ),
                _DesktopNavBarItem(
                  destination: DeskconnDestination.apps,
                  color: widget.settingsSelected || widget.machinesSelected ? unselectedColor : selectedColor,
                  onTap: widget.onWindowsTap,
                  selected: !widget.settingsSelected && !widget.machinesSelected,
                ),
                _DesktopNavBarItem(
                  destination: DeskconnDestination.settings,
                  color: widget.settingsSelected ? selectedColor : unselectedColor,
                  onTap: widget.onSettingsTap,
                  selected: widget.settingsSelected,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopNavBarItem extends StatelessWidget {
  final DeskconnDestination destination;
  final Color color;
  final VoidCallback onTap;
  final bool selected;

  const _DesktopNavBarItem({
    required this.destination,
    required this.color,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(destination.icon, size: 20, color: color),
                const SizedBox(height: 2),
                Text(
                  destination.label,
                  style: DeskconnText.caption.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The wallpaper a desktop shows until it has its own.
class DefaultWallpaper extends StatelessWidget {
  const DefaultWallpaper({super.key});

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [DeskconnOverlay.wallpaperStart, DeskconnOverlay.wallpaperMid, DeskconnOverlay.wallpaperEnd],
        ),
      ),
    );
  }
}
