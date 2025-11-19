class ConversionResult {
  final String from;
  final String to;
  final double price;

  ConversionResult({
    required this.from,
    required this.to,
    required this.price,
  });

  factory ConversionResult.fromJson(String from, String to, Map<String, dynamic> json) {
    return ConversionResult(
      from: from,
      to: to,
      price: (json[from][to] as num).toDouble(),
    );
  }
}
