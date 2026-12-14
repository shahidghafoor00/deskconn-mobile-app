import 'package:deskconn_mobile_app/theme/colors.dart';
import 'package:deskconn_mobile_app/theme/type_scale.dart';
import 'package:deskconn_mobile_app/widgets/validators.dart';
import 'package:flutter/material.dart';

/// Ticks off each of [Validators.passwordRules] as [password] meets it.
class PasswordRulesChecklist extends StatelessWidget {
  final String password;

  const PasswordRulesChecklist({super.key, required this.password});

  @override
  Widget build(BuildContext context) {
    final palette = DeskconnPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final rule in Validators.passwordRules)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: _RuleRow(label: rule.label, met: rule.test(password), palette: palette),
          ),
      ],
    );
  }
}

class _RuleRow extends StatelessWidget {
  final String label;
  final bool met;
  final DeskconnPalette palette;

  const _RuleRow({required this.label, required this.met, required this.palette});

  @override
  Widget build(BuildContext context) {
    final color = met ? palette.statusOnline : palette.subtle;

    return Semantics(
      label: '$label, ${met ? 'met' : 'not met'}',
      excludeSemantics: true,
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            child: Icon(
              met ? Icons.check_circle : Icons.radio_button_unchecked,
              key: ValueKey(met),
              size: 16,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Text(label, style: DeskconnText.label.copyWith(color: met ? palette.text : palette.subtle)),
        ],
      ),
    );
  }
}
