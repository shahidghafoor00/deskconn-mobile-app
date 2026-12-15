import 'package:deskconn_mobile_app/theme/colors.dart';
import 'package:deskconn_mobile_app/theme/spacing.dart';
import 'package:deskconn_mobile_app/theme/type_scale.dart';
import 'package:flutter/material.dart';

/// Avatar initial, name and a subtitle line, as at the top of the account screens.
class ProfileHeader extends StatelessWidget {
  final String name;
  final String subtitle;

  const ProfileHeader({super.key, required this.name, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final palette = DeskconnPalette.of(context);
    final scheme = Theme.of(context).colorScheme;
    final initial = name.isNotEmpty ? name.characters.first.toUpperCase() : '?';

    return Row(
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          child: Text(initial, style: DeskconnText.headline),
        ),
        const SizedBox(width: DeskconnSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: DeskconnText.title.copyWith(color: palette.heading),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: DeskconnText.body.copyWith(color: palette.muted),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
