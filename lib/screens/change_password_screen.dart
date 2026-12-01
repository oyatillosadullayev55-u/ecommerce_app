import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/common.dart';
import '../widgets/password_field.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final ok = await runAction(
      context,
      () => context.read<AuthProvider>().changePassword(_password.text),
      success: 'Parol o\'zgartirildi',
    );
    if (!mounted) return;
    if (ok) {
      navigator.pop();
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parolni o\'zgartirish')),
      body: FormBody(
        formKey: _form,
        children: [
          PasswordField(
            controller: _password,
            label: 'Yangi parol',
            validator: Validators.password,
          ),
          PasswordField(
            controller: _repeat,
            label: 'Parolni takrorlang',
            validator: (v) => v == _password.text ? null : 'Parollar mos emas',
          ),
          SubmitButton(busy: _busy, label: 'Saqlash', onPressed: _save),
        ],
      ),
    );
  }
}
