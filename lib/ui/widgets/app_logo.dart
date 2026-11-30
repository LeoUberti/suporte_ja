import 'package:flutter/material.dart';

/// Logo do app (asset) com fallback para um ícone.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      height: size,
      width: size,
      errorBuilder: (context, error, stack) => Icon(
        Icons.support_agent,
        size: size,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
