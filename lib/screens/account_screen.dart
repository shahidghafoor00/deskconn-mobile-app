import 'package:deskconn_mobile_app/core/constants.dart';
import 'package:deskconn_mobile_app/core/errors/deskconn_error_mapper.dart';
import 'package:deskconn_mobile_app/core/errors/deskconn_error_messages.dart';
import 'package:deskconn_mobile_app/core/wamp/ui.dart';
import 'package:deskconn_mobile_app/providers/session_provider.dart';
import 'package:deskconn_mobile_app/screens/account_information_screen.dart';
import 'package:deskconn_mobile_app/screens/change_password_screen.dart';
import 'package:deskconn_mobile_app/screens/sign_in_screen.dart';
import 'package:deskconn_mobile_app/theme/colors.dart';
import 'package:deskconn_mobile_app/theme/spacing.dart';
import 'package:deskconn_mobile_app/theme/type_scale.dart';
import 'package:deskconn_mobile_app/widgets/app_card.dart';
import 'package:deskconn_mobile_app/widgets/app_shell.dart';
import 'package:deskconn_mobile_app/widgets/app_snack_bar.dart';
import 'package:deskconn_mobile_app/widgets/profile_header.dart';
import 'package:deskconn_mobile_app/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  bool deleting = false;

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return AlertDialog(
          icon: Icon(Icons.warning_amber_rounded, color: scheme.error),
          title: const Text('Delete account?'),
          content: const Text(
            'Your account and access to all your desktops will be permanently removed. This cannot be undone.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete account'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) _delete();
  }

  Future<void> _delete() async {
    FocusScope.of(context).unfocus();
    final session = context.read<SessionProvider>();
    setState(() => deleting = true);

    try {
      await session.cloudCall(DeskconnProcedures.accountDelete);
    } catch (e) {
      if (!mounted) return;
      setState(() => deleting = false);
      AppSnackBar.showError(
        context,
        DeskconnErrorMapper.messageFor(e, fallback: DeskconnErrorMessages.accountDeleteFailed),
      );
      return;
    }

    await session.logout();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const SignInScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final account = session.account;
    final standalone = session.standalone;

    if (standalone != null) {
      return AppShell(
        title: 'Account',
        currentSection: AppShellSection.account,
        body: _AccountList(
          children: [
            ProfileHeader(name: standalone.authId, subtitle: standalone.address),
            const SizedBox(height: DeskconnSpacing.lg),
            AppCard(
              child: Column(
                children: [
                  _InfoTile(label: 'Machine', value: standalone.address),
                  const Divider(height: 1),
                  _InfoTile(label: 'Username', value: standalone.authId),
                ],
              ),
            ),
            const SizedBox(height: DeskconnSpacing.sm),
            Text(
              'Signed in to a standalone machine, without a Deskconn account.',
              style: DeskconnText.caption.copyWith(color: DeskconnPalette.of(context).subtle),
            ),
          ],
        ),
      );
    }

    if (account == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final scheme = Theme.of(context).colorScheme;

    return AppShell(
      title: 'Account',
      currentSection: AppShellSection.account,
      body: _AccountList(
        children: [
          const SectionHeader(title: 'ACCOUNT'),
          _TileCard(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('Account information'),
                  subtitle: const Text('Your name and email'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () =>
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountInformationScreen())),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text('Password'),
                  subtitle: const Text('Change the password you sign in with'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChangePasswordScreen())),
                ),
              ],
            ),
          ),
          const SizedBox(height: DeskconnSpacing.lg),
          const SectionHeader(title: 'DANGER ZONE'),
          _TileCard(
            child: ListTile(
              leading: Icon(Icons.delete_outline, color: scheme.error),
              title: Text('Delete account', style: TextStyle(color: scheme.error)),
              subtitle: const Text('Permanently remove your account and data'),
              trailing: deleting
                  ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : null,
              onTap: deleting ? null : _confirmDelete,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountList extends StatelessWidget {
  final List<Widget> children;

  const _AccountList({required this.children});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(padding: const EdgeInsets.all(DeskconnSpacing.lg), children: children),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return ListTile(title: Text(label), subtitle: SelectableText(value));
  }
}

/// An [AppCard] whose list tiles show their ink inside its rounded corners.
class _TileCard extends StatelessWidget {
  final Widget child;

  const _TileCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(DeskconnUI.cardRadius),
        child: Material(type: MaterialType.transparency, child: child),
      ),
    );
  }
}
