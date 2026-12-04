enum UserRole {
  customer,
  merchant;

  String get apiValue => name.toUpperCase();

  static UserRole fromApi(String value) {
    switch (value.toUpperCase()) {
      case 'CUSTOMER':
        return UserRole.customer;
      case 'MERCHANT':
        return UserRole.merchant;
      default:
        throw FormatException('Unsupported user role: $value');
    }
  }

  static UserRole fromStorage(String value) => fromApi(value);
}
