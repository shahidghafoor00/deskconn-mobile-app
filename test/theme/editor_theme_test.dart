import 'package:deskconn_mobile_app/theme/app_theme.dart';
import 'package:deskconn_mobile_app/theme/editor_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_highlight/styles/github.dart';
import 'package:re_highlight/styles/monokai-sublime.dart';

void main() {
  test('each app theme carries the editor colours of the same brightness', () {
    final light = DeskconnTheme.light().extension<DeskconnEditorTheme>();
    final dark = DeskconnTheme.dark().extension<DeskconnEditorTheme>();

    expect(light, same(DeskconnEditorTheme.light));
    expect(dark, same(DeskconnEditorTheme.dark));
    expect(light!.syntax, same(githubTheme));
    expect(dark!.syntax, same(monokaiSublimeTheme));
  });

  test('the editor colours keep text readable on their background', () {
    for (final editor in [DeskconnEditorTheme.light, DeskconnEditorTheme.dark]) {
      final text = editor.text.computeLuminance();
      final background = editor.background.computeLuminance();
      final contrast = (text > background ? (text + 0.05) / (background + 0.05) : (background + 0.05) / (text + 0.05));
      expect(contrast, greaterThan(7), reason: '${editor.brightness} editor text must meet WCAG AAA contrast');
    }
  });

  test('git status colours in the file tree are readable on the drawer', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
    }

    for (final editor in [DeskconnEditorTheme.light, DeskconnEditorTheme.dark]) {
      for (final color in [editor.modified, editor.untracked, editor.ignored]) {
        expect(contrast(color, editor.bar), greaterThanOrEqualTo(4.5), reason: '${editor.brightness} $color on bar');
      }
    }
  });

  testWidgets('the editor Material theme matches the app theme brightness', (tester) async {
    for (final appTheme in [DeskconnTheme.light(), DeskconnTheme.dark()]) {
      late ThemeData editorTheme;
      await tester.pumpWidget(
        MaterialApp(
          theme: appTheme,
          home: Builder(
            builder: (context) {
              editorTheme = DeskconnEditorTheme.of(context).materialTheme(Theme.of(context));
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(editorTheme.colorScheme.brightness, appTheme.brightness);
      expect(editorTheme.scaffoldBackgroundColor, appTheme.extension<DeskconnEditorTheme>()!.background);
    }
  });
}
