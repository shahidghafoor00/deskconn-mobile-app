import 'package:deskconn_mobile_app/core/constants.dart';
import 'package:deskconn_mobile_app/core/errors/deskconn_error_mapper.dart';
import 'package:deskconn_mobile_app/core/errors/deskconn_error_messages.dart';
import 'package:deskconn_mobile_app/core/wamp/ui.dart';
import 'package:deskconn_mobile_app/providers/session_provider.dart';
import 'package:deskconn_mobile_app/theme/colors.dart';
import 'package:deskconn_mobile_app/theme/spacing.dart';
import 'package:deskconn_mobile_app/theme/type_scale.dart';
import 'package:deskconn_mobile_app/widgets/app_card.dart';
import 'package:deskconn_mobile_app/widgets/app_snack_bar.dart';
import 'package:deskconn_mobile_app/widgets/password_rules_checklist.dart';
import 'package:deskconn_mobile_app/widgets/validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _confirmFocus = FocusNode();

  bool _saving = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _error;

  bool get _meetsRules => Validators.isPasswordValid(_passCtrl.text);
  bool get _matches => _passCtrl.text.isNotEmpty && _passCtrl.text == _confirmCtrl.text;
  bool get _canSubmit => !_saving && _meetsRules && _matches;

  @override
  void dispose() {
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await context.read<SessionProvider>().cloudCall(
        DeskconnProcedures.accountUpdate,
        kwargs: {'password': _passCtrl.text},
      );
      TextInput.finishAutofillContext();
      if (!mounted) return;
      AppSnackBar.showSuccess(context, DeskconnErrorMessages.passwordChanged);
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = DeskconnErrorMapper.messageFor(e, fallback: DeskconnErrorMessages.passwordChangeFailed);
      });
    }
  }

  Widget _visibilityToggle(bool obscured, VoidCallback onPressed) {
    return IconButton(
      tooltip: obscured ? 'Show password' : 'Hide password',
      icon: Icon(obscured ? Icons.visibility_off_outlined : Icons.visibility_outlined),
      onPressed: onPressed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = DeskconnPalette.of(context);
    final scheme = Theme.of(context).colorScheme;
    final showMismatch = _confirmCtrl.text.isNotEmpty && !_matches;
    final email = (context.watch<SessionProvider>().account?['email'] as String? ?? '').trim();

    return Scaffold(
      appBar: AppBar(title: const Text('Change password')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(DeskconnSpacing.lg),
              children: [
                Text('Choose a new password', style: DeskconnText.title.copyWith(color: palette.heading)),
                const SizedBox(height: DeskconnSpacing.xs),
                Text(
                  'Use a strong password that you don\'t use for other accounts.',
                  style: DeskconnText.body.copyWith(color: palette.muted),
                ),
                const SizedBox(height: DeskconnSpacing.lg),
                AppCard(
                  padding: const EdgeInsets.all(DeskconnSpacing.md),
                  child: AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Password managers save the new password against this username.
                        TextFormField(
                          initialValue: email,
                          readOnly: true,
                          enabled: false,
                          autofillHints: const [AutofillHints.username],
                          decoration: const InputDecoration(labelText: 'Account', prefixIcon: Icon(Icons.mail_outline)),
                        ),
                        const SizedBox(height: DeskconnSpacing.md),
                        TextField(
                          controller: _passCtrl,
                          obscureText: _obscurePassword,
                          enabled: !_saving,
                          autofocus: true,
                          autofillHints: const [AutofillHints.newPassword],
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'New password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: _visibilityToggle(
                              _obscurePassword,
                              () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) => _confirmFocus.requestFocus(),
                        ),
                        const SizedBox(height: DeskconnSpacing.sm),
                        PasswordRulesChecklist(password: _passCtrl.text),
                        const SizedBox(height: DeskconnSpacing.md),
                        TextField(
                          controller: _confirmCtrl,
                          focusNode: _confirmFocus,
                          obscureText: _obscureConfirm,
                          enabled: !_saving,
                          autofillHints: const [AutofillHints.newPassword],
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: 'Confirm new password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            errorText: showMismatch ? 'Passwords do not match' : null,
                            suffixIcon: _visibilityToggle(
                              _obscureConfirm,
                              () => setState(() => _obscureConfirm = !_obscureConfirm),
                            ),
                          ),
                          onChanged: (_) => setState(() {}),
                          onSubmitted: (_) => _submit(),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: DeskconnSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(DeskconnSpacing.sm),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(DeskconnSpacing.xs),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, size: 20, color: scheme.onErrorContainer),
                        const SizedBox(width: DeskconnSpacing.xs),
                        Expanded(
                          child: Text(_error!, style: DeskconnText.body.copyWith(color: scheme.onErrorContainer)),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: DeskconnSpacing.lg),
                SizedBox(
                  height: DeskconnUI.buttonHeight,
                  child: FilledButton(
                    onPressed: _canSubmit ? _submit : null,
                    child: _saving
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Update password'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
