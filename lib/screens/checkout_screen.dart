import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../core/validators.dart';
import '../models/order.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/common.dart';
import 'orders_screen.dart';

/// To'lov turlari. Swagger'da ruxsat etilgan qiymatlar ko'rsatilmagan; server
/// boshqa qiymat kutsa, faqat shu joyni o'zgartiring.
const paymentTypes = {'cash': 'Naqd pul', 'card': 'Karta'};

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  final _street = TextEditingController();
  final _apartment = TextEditingController();
  final _city = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _company = TextEditingController();
  final _coupon = TextEditingController();
  String _payment = paymentTypes.keys.first;
  bool _saveData = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<AuthProvider>().profile;
    if (profile == null) return;
    _street.text = profile.address.characters.take(50).toString();
    final contact = profile.emailOrPhone;
    (contact.contains('@') ? _email : _phone).text = contact;
  }

  @override
  void dispose() {
    for (final c in [
      _street,
      _apartment,
      _city,
      _phone,
      _email,
      _company,
      _coupon,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final cart = context.read<CartProvider>();
    if (cart.items.isEmpty) {
      showMessage(context, 'Savat bo\'sh');
      return;
    }
    final request = OrderRequest(
      streetAddress: _street.text.trim(),
      apartment: _apartment.text.trim(),
      city: _city.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      company: _company.text.trim(),
      couponCode: _coupon.text.trim(),
      paymentType: _payment,
      saveData: _saveData,
      payingAmount: cart.total,
      cartItemIds: cart.items.map((i) => i.id).toList(),
    );

    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final ok = await runAction(
      context,
      () => cart.checkout(request),
      success: 'Buyurtma qabul qilindi',
    );
    if (!mounted) return;
    if (ok) {
      navigator.pushReplacement(
        MaterialPageRoute(builder: (_) => const OrdersScreen()),
      );
    } else {
      setState(() => _busy = false);
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    int? maxLength,
    TextInputType? keyboard,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLength: maxLength,
      keyboardType: keyboard,
      textInputAction: TextInputAction.next,
      validator: validator,
      decoration: InputDecoration(labelText: label, counterText: ''),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = context.select<CartProvider, double>((c) => c.total);
    return Scaffold(
      appBar: AppBar(title: const Text('Buyurtma berish')),
      body: FormBody(
        formKey: _form,
        children: [
          _field(
            _city,
            'Shahar *',
            maxLength: 30,
            validator: Validators.required,
          ),
          _field(
            _street,
            'Ko\'cha, uy *',
            maxLength: 50,
            validator: Validators.required,
          ),
          _field(_apartment, 'Xonadon', maxLength: 50),
          _field(
            _phone,
            'Telefon *',
            maxLength: 13,
            keyboard: TextInputType.phone,
            validator: Validators.phone,
          ),
          _field(
            _email,
            'Email *',
            maxLength: 254,
            keyboard: TextInputType.emailAddress,
            validator: Validators.email,
          ),
          _field(_company, 'Kompaniya', maxLength: 60),
          _field(_coupon, 'Kupon kodi'),
          SegmentedButton<String>(
            segments: [
              for (final e in paymentTypes.entries)
                ButtonSegment(value: e.key, label: Text(e.value)),
            ],
            selected: {_payment},
            onSelectionChanged: (s) => setState(() => _payment = s.first),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Ma\'lumotlarni saqlash'),
            value: _saveData,
            onChanged: (v) => setState(() => _saveData = v),
          ),
          Text(
            'To\'lov summasi: ${formatPrice(total)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SubmitButton(busy: _busy, label: 'Tasdiqlash', onPressed: _submit),
        ],
      ),
    );
  }
}
