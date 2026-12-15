import 'package:deskconn_mobile_app/theme/app_theme.dart';
import 'package:deskconn_mobile_app/widgets/otp_code_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<String>> pumpField(WidgetTester tester, TextEditingController controller) async {
  final completed = <String>[];
  await tester.pumpWidget(
    MaterialApp(
      theme: DeskconnTheme.light(),
      home: Scaffold(
        body: OtpCodeField(controller: controller, onCompleted: completed.add),
      ),
    ),
  );
  return completed;
}

void main() {
  testWidgets('fires onCompleted once the last digit is typed', (tester) async {
    final controller = TextEditingController();
    final completed = await pumpField(tester, controller);
    final fields = find.byType(EditableText);

    for (var i = 0; i < 5; i++) {
      await tester.enterText(fields.at(i), '${i + 1}');
    }
    expect(completed, isEmpty);

    await tester.enterText(fields.at(5), '6');
    expect(completed, ['123456']);
  });

  testWidgets('fires onCompleted when a full code is pasted', (tester) async {
    final controller = TextEditingController();
    final completed = await pumpField(tester, controller);

    await tester.enterText(find.byType(EditableText).first, '654321');
    expect(completed, ['654321']);
  });

  testWidgets('fires again after a digit of a full code is corrected', (tester) async {
    final controller = TextEditingController();
    final completed = await pumpField(tester, controller);
    final fields = find.byType(EditableText);

    await tester.enterText(fields.first, '123456');
    await tester.enterText(fields.at(5), '');
    await tester.enterText(fields.at(5), '9');
    expect(completed, ['123456', '123459']);
  });

  testWidgets('lets go of focus when a middle box completes the code', (tester) async {
    final controller = TextEditingController();
    final completed = await pumpField(tester, controller);
    final fields = find.byType(EditableText);

    for (final (index, digit) in [(0, '1'), (2, '3'), (3, '4'), (4, '5'), (5, '6')]) {
      await tester.enterText(fields.at(index), digit);
    }
    await tester.enterText(fields.at(1), '2');
    await tester.pump();

    expect(completed, ['123456']);
    for (final field in tester.widgetList<EditableText>(fields)) {
      expect(field.focusNode.hasFocus, isFalse);
    }
  });

  testWidgets('does not fire when the code is set from outside', (tester) async {
    final controller = TextEditingController();
    final completed = await pumpField(tester, controller);

    controller.text = '123456';
    await tester.pump();
    expect(completed, isEmpty);
  });
}
