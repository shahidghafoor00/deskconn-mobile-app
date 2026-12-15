import 'package:deskconn_mobile_app/widgets/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  bool rule(String label, String v) => Validators.passwordRules.firstWhere((r) => r.label == label).test(v);

  test('a password meeting every rule is valid', () {
    expect(Validators.isPasswordValid('Abcdef1!'), isTrue);
  });

  test('each missing requirement makes a password invalid', () {
    expect(Validators.isPasswordValid('Abcde1!'), isFalse); // 7 characters
    expect(Validators.isPasswordValid('abcdef1!'), isFalse); // no uppercase
    expect(Validators.isPasswordValid('ABCDEF1!'), isFalse); // no lowercase
    expect(Validators.isPasswordValid('Abcdefg!'), isFalse); // no number
    expect(Validators.isPasswordValid('Abcdefg1'), isFalse); // no special character
  });

  test('rules report individually for the checklist', () {
    expect(rule('At least 8 characters', 'abcdefgh'), isTrue);
    expect(rule('One uppercase letter', 'abcdefgh'), isFalse);
    expect(rule('One special character', 'a?'), isTrue);
  });

  test('password() explains the requirement', () {
    expect(Validators.password(''), 'Password is required');
    expect(Validators.password('weak'), Validators.passwordRequirement);
    expect(Validators.password('Abcdef1!'), isNull);
  });
}
