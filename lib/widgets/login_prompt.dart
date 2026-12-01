import 'package:flutter/material.dart';

import 'common.dart';

/// Mehmon foydalanuvchiga shaxsiy sahifalar o'rnida ko'rsatiladi.
class LoginPrompt extends StatelessWidget {
  const LoginPrompt({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MessageView(
      icon: Icons.lock_outline,
      message: message,
      actionLabel: 'Kirish',
      onAction: () => requireLogin(context),
    );
  }
}
