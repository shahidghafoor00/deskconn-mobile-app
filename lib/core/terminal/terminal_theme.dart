import 'package:deskconn_mobile_app/theme/terminal_colors.dart';
import 'package:xterm/ui.dart';

const kTerminalAccent = DeskconnTerminal.accent;
const kTerminalSelection = DeskconnTerminal.selection;

int _channel(double value) => (value * 255).round();
final int kTerminalAccentR = _channel(kTerminalAccent.r);
final int kTerminalAccentG = _channel(kTerminalAccent.g);
final int kTerminalAccentB = _channel(kTerminalAccent.b);

final kTerminalTheme = _buildTerminalTheme();

TerminalTheme _buildTerminalTheme() {
  const base = TerminalThemes.defaultTheme;
  return TerminalTheme(
    cursor: base.cursor,
    selection: kTerminalSelection,
    foreground: base.foreground,
    background: base.background,
    black: base.black,
    red: base.red,
    green: base.green,
    yellow: base.yellow,
    blue: base.blue,
    magenta: base.magenta,
    cyan: base.cyan,
    white: base.white,
    brightBlack: base.brightBlack,
    brightRed: base.brightRed,
    brightGreen: base.brightGreen,
    brightYellow: base.brightYellow,
    brightBlue: base.brightBlue,
    brightMagenta: base.brightMagenta,
    brightCyan: base.brightCyan,
    brightWhite: base.brightWhite,
    searchHitBackground: base.searchHitBackground,
    searchHitBackgroundCurrent: base.searchHitBackgroundCurrent,
    searchHitForeground: base.searchHitForeground,
  );
}
