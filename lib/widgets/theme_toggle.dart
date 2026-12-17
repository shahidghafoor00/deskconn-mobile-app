import 'package:deskconn_mobile_app/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ThemeToggleButton extends StatelessWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context) {
    // Go by the theme on screen, not the setting: under System Default the setting says neither.
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return IconButton(
      icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
      tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
      onPressed: () => context.read<ThemeProvider>().setTheme(isDark ? ThemeMode.light : ThemeMode.dark),
    );
  }
}
