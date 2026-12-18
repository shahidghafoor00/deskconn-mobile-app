import 'package:deskconn_mobile_app/widgets/dismiss_keyboard_on_tap.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The app wraps everything, above MaterialApp, in DismissKeyboardOnTap (see DeskconnApp).
Future<void> _pump(WidgetTester tester, VoidCallback onButton, {FocusNode? other}) {
  return tester.pumpWidget(
    DismissKeyboardOnTap(
      child: MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const TextField(),
              // Stands in for the terminal or code editor: focusable, but not a text field.
              if (other != null) Focus(focusNode: other, child: const SizedBox(height: 40)),
              ElevatedButton(onPressed: onButton, child: const Text('Button')),
              const SizedBox(height: 300, width: double.infinity),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('tapping outside a text field closes the keyboard', (tester) async {
    await _pump(tester, () {});
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tapAt(const Offset(400, 500));
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.context?.widget, isNot(isA<EditableText>()));
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('buttons still get their taps', (tester) async {
    var pressed = 0;
    await _pump(tester, () => pressed++);
    await tester.tap(find.text('Button'));
    await tester.pump();
    expect(pressed, 1);
  });

  testWidgets('tapping outside leaves focus that is not a text field, like the terminal', (tester) async {
    final terminal = FocusNode();
    addTearDown(terminal.dispose);
    await _pump(tester, () {}, other: terminal);
    terminal.requestFocus();
    await tester.pump();

    await tester.tapAt(const Offset(400, 500));
    await tester.pump();
    expect(terminal.hasFocus, isTrue);
  });
}
