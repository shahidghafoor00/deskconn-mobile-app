import 'dart:async';

import 'package:deskconn_mobile_app/widgets/validators.dart';
import 'package:flutter/widgets.dart';

/// Checks an email field as the user goes, so a wrong email says why before the form can be sent,
/// whose button stays disabled until the email is valid:
/// - on leaving the field, at once;
/// - after a short pause in typing, without leaving the field;
/// - while an error is showing, on every keystroke, so it goes the moment the email is right.
/// An empty field shows nothing.
class EmailCheck {
  EmailCheck(this.controller, {required this.showError, required this.isActive}) {
    focusNode.addListener(_onFocusChange);
    controller.addListener(_onTextChange);
  }

  final TextEditingController controller;

  /// Shows the error under the field, or clears it when given null.
  final ValueChanged<String?> showError;

  /// False while the field's screen is covered by another one, so opening another screen does not
  /// count as leaving the field.
  final bool Function() isActive;

  /// Give this to the email field.
  final focusNode = FocusNode();

  static const pause = Duration(milliseconds: 1200);

  Timer? _pauseTimer;
  bool _showing = false;

  /// Call from the email field's onChanged.
  void onChanged(String _) {
    _pauseTimer?.cancel();
    if (_showing) {
      _check();
    } else if (controller.text.trim().isNotEmpty) {
      _pauseTimer = Timer(pause, _check);
    }
  }

  /// An emptied field, by the user or by the screen clearing its form, starts over: the next email
  /// typed gets the pause before any error, not an error on its first letter.
  void _onTextChange() {
    if (controller.text.isNotEmpty) return;
    _pauseTimer?.cancel();
    _showing = false;
  }

  void _onFocusChange() {
    if (focusNode.hasFocus) return;
    _pauseTimer?.cancel();
    _check();
  }

  void _check() {
    if (!isActive()) return;
    final error = controller.text.trim().isEmpty ? null : Validators.email(controller.text);
    _showing = error != null;
    showError(error);
  }

  void dispose() {
    controller.removeListener(_onTextChange);
    _pauseTimer?.cancel();
    focusNode.dispose();
  }
}
