import 'package:flutter/widgets.dart';

/// Closes the keyboard when the user taps outside a text field: a tap that no widget underneath
/// handles takes focus away from the focused text field.
///
/// Only text fields are unfocused. The terminal and the code editor take keyboard input through
/// their own focus nodes, not text fields, so taps on their bars or empty space leave them focused
/// and typing.
class DismissKeyboardOnTap extends StatelessWidget {
  const DismissKeyboardOnTap({super.key, required this.child});

  final Widget child;

  static void _dismiss() {
    final focus = FocusManager.instance.primaryFocus;
    final inTextField = focus?.context?.findAncestorWidgetOfExactType<EditableText>() != null;
    if (inTextField) focus!.unfocus();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(onTap: _dismiss, child: child);
}
