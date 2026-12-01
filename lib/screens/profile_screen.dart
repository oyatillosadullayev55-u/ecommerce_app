import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../widgets/common.dart';
import '../widgets/login_prompt.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';
import 'orders_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: auth.isLoggedIn
          ? _content(context, auth)
          : const LoginPrompt(message: 'Profilingizga kiring'),
    );
  }

  Widget _content(BuildContext context, AuthProvider auth) {
    final profile = auth.profile;

    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

    return RefreshIndicator(
      onRefresh: auth.loadProfile,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (profile != null) ...[
            const SizedBox(height: 16),
            const Center(
              child: CircleAvatar(
                radius: 40,
                child: Icon(Icons.person, size: 40),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              profile.fullName,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(profile.emailOrPhone, textAlign: TextAlign.center),
            if (profile.address.isNotEmpty)
              Text(profile.address, textAlign: TextAlign.center),
            const SizedBox(height: 16),
          ] else if (auth.profileError != null)
            ListTile(
              leading: const Icon(Icons.error_outline),
              title: Text(auth.profileError!),
              trailing: const Icon(Icons.refresh),
              onTap: auth.loadProfile,
            )
          else
            const LinearProgressIndicator(),
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Buyurtmalarim'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => open(const OrdersScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Profilni tahrirlash'),
            trailing: const Icon(Icons.chevron_right),
            enabled: profile != null,
            onTap: () => open(EditProfileScreen(profile: profile!)),
          ),
          ListTile(
            leading: const Icon(Icons.password),
            title: const Text('Parolni o\'zgartirish'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => open(const ChangePasswordScreen()),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Chiqish'),
            onTap: () async {
              final yes = await confirm(
                context,
                title: 'Akkauntdan chiqasizmi?',
                action: 'Chiqish',
              );
              if (yes && context.mounted) {
                await runAction(context, auth.logout);
              }
            },
          ),
        ],
      ),
    );
  }
}
