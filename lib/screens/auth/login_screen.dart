import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common.dart';
import '../../widgets/password_field.dart';
import 'register_screen.dart';

/// Muvaffaqiyatli kirilsa `true` bilan yopiladi.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final ok = await runAction(
      context,
      () => context.read<AuthProvider>().login(
        _login.text.trim(),
        _password.text,
      ),
    );
    if (!mounted) return;
    if (ok) {
      navigator.pop(true);
    } else {
      setState(() => _busy = false);
    }
  }

  Future<void> _register() async {
    final navigator = Navigator.of(context);
    final ok = await navigator.push<bool>(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
    if (ok == true && mounted) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kirish')),
      body: FormBody(
        formKey: _form,
        children: [
          TextFormField(
            controller: _login,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Email yoki telefon'),
          ),
          PasswordField(controller: _password, validator: Validators.required),
          SubmitButton(busy: _busy, label: 'Kirish', onPressed: _submit),
          TextButton(
            onPressed: _busy ? null : _register,
            child: const Text('Ro\'yxatdan o\'tish'),
          ),
        ],
      ),
    );
  }
}
