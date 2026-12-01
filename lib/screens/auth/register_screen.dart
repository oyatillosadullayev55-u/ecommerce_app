import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/validators.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart';
import '../../widgets/common.dart';
import '../../widgets/password_field.dart';

/// Ro'yxatdan o'tib, avtomatik kiradi. Kirilsa `true` bilan yopiladi.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _login = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final users = context.read<UserService>();
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    final login = _login.text.trim();
    setState(() => _busy = true);

    final registered = await runAction(
      context,
      () => users.register(
        firstName: _name.text.trim(),
        emailOrPhone: login,
        password: _password.text,
      ),
      success: 'Ro\'yxatdan o\'tdingiz',
    );
    if (!mounted) return;
    if (!registered) {
      setState(() => _busy = false);
      return;
    }
    final loggedIn = await runAction(
      context,
      () => auth.login(login, _password.text),
    );
    // Avtomatik kirish o'tmasa, kirish oynasiga qaytamiz.
    if (mounted) navigator.pop(loggedIn);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ro\'yxatdan o\'tish')),
      body: FormBody(
        formKey: _form,
        children: [
          TextFormField(
            controller: _name,
            maxLength: 30,
            textInputAction: TextInputAction.next,
            validator: Validators.required,
            decoration: const InputDecoration(
              labelText: 'Ism',
              counterText: '',
            ),
          ),
          TextFormField(
            controller: _login,
            maxLength: 100,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: Validators.emailOrPhone,
            decoration: const InputDecoration(
              labelText: 'Email yoki telefon',
              counterText: '',
            ),
          ),
          PasswordField(controller: _password, validator: Validators.password),
          SubmitButton(
            busy: _busy,
            label: 'Ro\'yxatdan o\'tish',
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
