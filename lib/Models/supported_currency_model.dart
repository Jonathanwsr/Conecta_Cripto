class SupportedCurrency {
  final String code;

  SupportedCurrency({required this.code});

  factory SupportedCurrency.fromJson(String code) {
    return SupportedCurrency(code: code.toUpperCase());
  }
}
