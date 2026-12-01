import '../core/json.dart';

class Profile {
  const Profile({
    required this.id,
    this.firstName = '',
    this.lastName = '',
    this.emailOrPhone = '',
    this.address = '',
  });

  final int id;
  final String firstName;
  final String lastName;
  final String emailOrPhone;
  final String address;

  String get fullName {
    final name = '$firstName $lastName'.trim();
    return name.isEmpty ? 'Foydalanuvchi' : name;
  }

  factory Profile.fromJson(Json json) => Profile(
    id: asInt(json['id']),
    firstName: asString(json['first_name']),
    lastName: asString(json['last_name']),
    emailOrPhone: asString(json['email_or_phone']),
    address: asString(json['address']),
  );
}
