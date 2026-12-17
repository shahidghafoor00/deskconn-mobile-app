import 'package:flutter/material.dart';
import 'package:re_highlight/styles/github.dart';
import 'package:re_highlight/styles/monokai-sublime.dart';

/// The text editor's colours, one set per app theme. The editor reads them with
/// [DeskconnEditorTheme.of], so it follows the app's light or dark theme.
@immutable
class DeskconnEditorTheme extends ThemeExtension<DeskconnEditorTheme> {
  const DeskconnEditorTheme({
    required this.brightness,
    required this.background,
    required this.bar,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.dirty,
    required this.added,
    required this.removed,
    required this.modified,
    required this.untracked,
    required this.ignored,
    required this.lineNumber,
    required this.cursorLine,
    required this.syntax,
  });

  final Brightness brightness;
  final Color background;
  final Color bar;
  final Color border;
  final Color text;
  final Color muted;
  final Color accent;

  /// Unsaved-changes dot.
  final Color dirty;
  final Color added;
  final Color removed;

  /// A changed line's gutter bar, and a modified file in the file tree.
  final Color modified;

  /// An untracked or newly added file in the file tree.
  final Color untracked;

  /// A git-ignored file in the file tree.
  final Color ignored;
  final Color lineNumber;
  final Color cursorLine;

  /// Syntax highlighting styles, keyed by highlight.js class name.
  final Map<String, TextStyle> syntax;

  static const light = DeskconnEditorTheme(
    brightness: Brightness.light,
    background: Color(0xFFFFFFFF),
    bar: Color(0xFFF6F8FA),
    border: Color(0xFFD0D7DE),
    text: Color(0xFF1F2328),
    muted: Color(0xFF656D76),
    accent: Color(0xFF0969DA),
    dirty: Color(0xFFBF8700),
    added: Color(0xFF1A7F37),
    removed: Color(0xFFCF222E),
    modified: Color(0xFF0969DA),
    untracked: Color(0xFFCF222E),
    ignored: Color(0xFF9A6700),
    lineNumber: Color(0xFF8C959F),
    cursorLine: Color(0x0A000000),
    syntax: githubTheme,
  );

  static const dark = DeskconnEditorTheme(
    brightness: Brightness.dark,
    background: Color(0xFF23241F),
    bar: Color(0xFF1B1C18),
    border: Color(0xFF34352F),
    text: Color(0xFFF8F8F2),
    muted: Color(0xFF8F908A),
    accent: Color(0xFF66D9EF),
    dirty: Color(0xFFF59E0B),
    added: Color(0xFF7EC699),
    removed: Color(0xFFF07178),
    modified: Color(0xFF7FB4E0),
    untracked: Color(0xFFF87171),
    ignored: Color(0xFFF59E0B),
    lineNumber: Color(0xFF5E5F58),
    cursorLine: Color(0x0AFFFFFF),
    syntax: monokaiSublimeTheme,
  );

  static DeskconnEditorTheme of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<DeskconnEditorTheme>() ?? (theme.brightness == Brightness.dark ? dark : light);
  }

  /// Material theme for the editor's own widgets (dialogs, menus, inputs), built from these colours.
  ThemeData materialTheme(ThemeData base) {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
    ).copyWith(primary: accent, surface: bar, onSurface: text, outline: border);
    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      dividerColor: border,
      iconTheme: base.iconTheme.copyWith(color: text),
      drawerTheme: base.drawerTheme.copyWith(backgroundColor: bar),
      dialogTheme: base.dialogTheme.copyWith(backgroundColor: bar),
      popupMenuTheme: base.popupMenuTheme.copyWith(color: bar),
    );
  }

  @override
  DeskconnEditorTheme copyWith({
    Brightness? brightness,
    Color? background,
    Color? bar,
    Color? border,
    Color? text,
    Color? muted,
    Color? accent,
    Color? dirty,
    Color? added,
    Color? removed,
    Color? modified,
    Color? untracked,
    Color? ignored,
    Color? lineNumber,
    Color? cursorLine,
    Map<String, TextStyle>? syntax,
  }) {
    return DeskconnEditorTheme(
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      bar: bar ?? this.bar,
      border: border ?? this.border,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      accent: accent ?? this.accent,
      dirty: dirty ?? this.dirty,
      added: added ?? this.added,
      removed: removed ?? this.removed,
      modified: modified ?? this.modified,
      untracked: untracked ?? this.untracked,
      ignored: ignored ?? this.ignored,
      lineNumber: lineNumber ?? this.lineNumber,
      cursorLine: cursorLine ?? this.cursorLine,
      syntax: syntax ?? this.syntax,
    );
  }

  @override
  DeskconnEditorTheme lerp(DeskconnEditorTheme? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    final half = t < 0.5;
    return DeskconnEditorTheme(
      brightness: half ? brightness : other.brightness,
      background: mix(background, other.background),
      bar: mix(bar, other.bar),
      border: mix(border, other.border),
      text: mix(text, other.text),
      muted: mix(muted, other.muted),
      accent: mix(accent, other.accent),
      dirty: mix(dirty, other.dirty),
      added: mix(added, other.added),
      removed: mix(removed, other.removed),
      modified: mix(modified, other.modified),
      untracked: mix(untracked, other.untracked),
      ignored: mix(ignored, other.ignored),
      lineNumber: mix(lineNumber, other.lineNumber),
      cursorLine: mix(cursorLine, other.cursorLine),
      syntax: half ? syntax : other.syntax,
    );
  }
}
