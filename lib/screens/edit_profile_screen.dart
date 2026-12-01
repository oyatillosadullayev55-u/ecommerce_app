import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/validators.dart';
import '../models/profile.dart';
import '../providers/auth_provider.dart';
import '../widgets/common.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.profile});

  final Profile profile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final _firstName = TextEditingController(text: widget.profile.firstName);
  late final _lastName = TextEditingController(text: widget.profile.lastName);
  late final _address = TextEditingController(text: widget.profile.address);

  // Server email va telefonni bitta `email_or_phone` maydonida qaytaradi.
  late final bool _isEmail = widget.profile.emailOrPhone.contains('@');
  late final _email = TextEditingController(
    text: _isEmail ? widget.profile.emailOrPhone : '',
  );
  late final _phone = TextEditingController(
    text: _isEmail ? '' : widget.profile.emailOrPhone,
  );
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_firstName, _lastName, _address, _email, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final fields = {
      'first_name': _firstName.text.trim(),
      'last_name': _lastName.text.trim(),
      'email': _email.text.trim(),
      'phone': _phone.text.trim(),
      'address': _address.text.trim(),
    }..removeWhere((_, value) => value.isEmpty);

    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final ok = await runAction(
      context,
      () => context.read<AuthProvider>().updateProfile(fields),
      success: 'Profil yangilandi',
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
      appBar: AppBar(title: const Text('Profilni tahrirlash')),
      body: FormBody(
        formKey: _form,
        children: [
          TextFormField(
            controller: _firstName,
            maxLength: 150,
            validator: Validators.required,
            decoration: const InputDecoration(
              labelText: 'Ism',
              counterText: '',
            ),
          ),
          TextFormField(
            controller: _lastName,
            maxLength: 150,
            decoration: const InputDecoration(
              labelText: 'Familiya',
              counterText: '',
            ),
          ),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.optional(Validators.email),
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            validator: Validators.optional(Validators.phone),
            decoration: const InputDecoration(labelText: 'Telefon'),
          ),
          TextFormField(
            controller: _address,
            decoration: const InputDecoration(labelText: 'Manzil'),
          ),
          const Text('Bo\'sh qoldirilgan maydonlar o\'zgarmaydi.'),
          SubmitButton(busy: _busy, label: 'Saqlash', onPressed: _save),
        ],
      ),
    );
  }
}
