/// Forma maydonlarini tekshirish. API'dagi cheklovlarga mos.
class Validators {
  Validators._();

  static String? required(String? v) =>
      (v ?? '').trim().isEmpty ? 'Maydonni to\'ldiring' : null;

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _phone = RegExp(r'^\+?\d{9,12}$');

  static String? email(String? v) =>
      _email.hasMatch((v ?? '').trim()) ? null : 'Email noto\'g\'ri';

  static String? phone(String? v) =>
      _phone.hasMatch((v ?? '').trim()) ? null : 'Masalan: +998901234567';

  static String? emailOrPhone(String? v) => email(v) == null || phone(v) == null
      ? null
      : 'Email yoki +998901234567 ko\'rinishida raqam';

  static String? password(String? v) =>
      (v ?? '').length < 8 ? 'Kamida 8 ta belgi' : null;

  /// Bo'sh qoldirish mumkin, to'ldirilsa tekshiriladi.
  static String? Function(String?) optional(
    String? Function(String?) validator,
  ) =>
      (v) => (v ?? '').trim().isEmpty ? null : validator(v);
}
