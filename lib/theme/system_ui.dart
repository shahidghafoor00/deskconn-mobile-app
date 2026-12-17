import 'package:deskconn_mobile_app/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DeskconnSystemUi {
  const DeskconnSystemUi._();

  /// For screens that stay dark in both themes (terminal, editor, media): light status bar icons,
  /// whichever theme the rest of the app is in.
  static final SystemUiOverlayStyle darkScreen = overlayStyle(Brightness.dark);

  static SystemUiOverlayStyle overlayStyle(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: isDark ? DeskconnColors.darkBackground : DeskconnColors.body,
      systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    );
  }
}
