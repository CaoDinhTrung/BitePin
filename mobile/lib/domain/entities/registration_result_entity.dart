import '../value_objects/email_address.dart';

class RegistrationResult {
  const RegistrationResult({required this.email});

  final EmailAddress email;
}
