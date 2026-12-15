import 'package:deskconn_mobile_app/core/constants.dart';
import 'package:deskconn_mobile_app/core/errors/deskconn_error_mapper.dart';
import 'package:deskconn_mobile_app/core/errors/deskconn_error_messages.dart';
import 'package:deskconn_mobile_app/core/wamp/ui.dart';
import 'package:deskconn_mobile_app/providers/session_provider.dart';
import 'package:deskconn_mobile_app/theme/spacing.dart';
import 'package:deskconn_mobile_app/widgets/app_card.dart';
import 'package:deskconn_mobile_app/widgets/app_snack_bar.dart';
import 'package:deskconn_mobile_app/widgets/profile_header.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AccountInformationScreen extends StatefulWidget {
  const AccountInformationScreen({super.key});

  @override
  State<AccountInformationScreen> createState() => _AccountInformationScreenState();
}

class _AccountInformationScreenState extends State<AccountInformationScreen> {
  final _nameCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = context.read<SessionProvider>().account?['name'] ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  bool get _canSave {
    final account = context.read<SessionProvider>().account;
    if (account == null || _saving) return false;
    final name = _nameCtrl.text.trim();
    return name.isNotEmpty && name != (account['name'] ?? '');
  }

  Future<void> _save() async {
    if (!_canSave) return;
    FocusScope.of(context).unfocus();

    final session = context.read<SessionProvider>();
    setState(() => _saving = true);

    try {
      final res = await session.cloudCall(DeskconnProcedures.accountUpdate, kwargs: {'name': _nameCtrl.text.trim()});
      if (!mounted) return;
      if (res.isNotEmpty) {
        session.updateAccount(Map<String, dynamic>.from(res[0] as Map));
      }
      AppSnackBar.showSuccess(context, DeskconnErrorMessages.profileUpdated);
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackBar.showError(
        context,
        DeskconnErrorMapper.messageFor(e, fallback: DeskconnErrorMessages.profileUpdateFailed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final account = context.watch<SessionProvider>().account;
    final name = (account?['name'] as String? ?? '').trim();
    final email = (account?['email'] as String? ?? '').trim();

    return Scaffold(
      appBar: AppBar(title: const Text('Account information')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(DeskconnSpacing.lg),
              children: [
                ProfileHeader(name: name.isEmpty ? email : name, subtitle: email),
                const SizedBox(height: DeskconnSpacing.lg),
                AppCard(
                  padding: const EdgeInsets.all(DeskconnSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _nameCtrl,
                        enabled: !_saving,
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.name],
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(labelText: 'Name', prefixIcon: Icon(Icons.person_outline)),
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => _save(),
                      ),
                      const SizedBox(height: DeskconnSpacing.md),
                      TextFormField(
                        initialValue: email,
                        enabled: false,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.mail_outline),
                          helperText: 'Your email can\'t be changed.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: DeskconnSpacing.lg),
                SizedBox(
                  height: DeskconnUI.buttonHeight,
                  child: FilledButton(
                    onPressed: _canSave ? _save : null,
                    child: _saving
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Save changes'),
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
