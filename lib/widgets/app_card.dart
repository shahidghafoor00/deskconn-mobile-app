import 'package:deskconn_mobile_app/core/wamp/ui.dart';
import 'package:deskconn_mobile_app/theme/colors.dart';
import 'package:flutter/material.dart';

/// The app's one card, for forms, grouped lists and tiles: the theme's card colour, large rounded
/// corners and a thin border, with no shadow. Its content is clipped to the corners, so list tiles
/// and taps inside show their ink within the card. Use it instead of Material's [Card], which the
/// design tokens test rejects outside this file.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;

  /// Makes the whole card a button.
  final VoidCallback? onTap;

  const AppCard({super.key, required this.child, this.padding, this.margin, this.width, this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = DeskconnPalette.of(context);
    final content = padding == null ? child : Padding(padding: padding!, child: child);

    final radius = BorderRadius.circular(DeskconnUI.cardRadius);
    return Container(
      width: width,
      margin: margin,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: palette.surface, borderRadius: radius),
      // The border is drawn over the content, so a pressed tile's highlight never hides it.
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: palette.cardBorder),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

/// The line between the tiles of an [AppCard]. It starts after the tiles' leading icons, or after
/// the card's left padding when [afterIcon] is false, and runs to the card's edge.
class AppCardDivider extends StatelessWidget {
  const AppCardDivider({super.key, this.afterIcon = true});

  final bool afterIcon;

  @override
  Widget build(BuildContext context) => Divider(height: 1, indent: afterIcon ? 56 : 16);
}
