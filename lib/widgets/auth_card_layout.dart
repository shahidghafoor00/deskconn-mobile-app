import 'package:deskconn_mobile_app/core/wamp/ui.dart';
import 'package:deskconn_mobile_app/widgets/app_card.dart';
import 'package:deskconn_mobile_app/widgets/logo.dart';
import 'package:flutter/material.dart';

/// The layout of the sign-in style forms: the logo above the form, in the app's one [AppCard].
class AuthCardLayout extends StatelessWidget {
  const AuthCardLayout({super.key, required this.child, this.alignment = const Alignment(0, -0.2)});

  final Widget child;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: alignment,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const DeskconnLogo(),
              const SizedBox(height: 32),
              AppCard(
                width: DeskconnUI.cardWidth,
                margin: const EdgeInsets.all(4),
                padding: const EdgeInsets.all(24),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
