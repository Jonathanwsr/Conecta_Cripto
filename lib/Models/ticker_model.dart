class MarketTicker {
  final String base;
  final String target;
  final String marketName;
  final double lastPrice;
  final double volume;
  final double? convertedLastUsd;
  final double? convertedLastBrl;

  MarketTicker({
    required this.base,
    required this.target,
    required this.marketName,
    required this.lastPrice,
    required this.volume,
    this.convertedLastUsd,
    this.convertedLastBrl,
  });

  factory MarketTicker.fromJson(Map<String, dynamic> json) {
    return MarketTicker(
      base: json['base'] ?? '',
      target: json['target'] ?? '',
      marketName: json['market']?['name'] ?? 'Desconhecido',
      lastPrice: (json['last'] ?? 0).toDouble(),
      volume: (json['volume'] ?? 0).toDouble(),
      convertedLastUsd:
          (json['converted_last']?['usd'] ?? 0).toDouble(),
      convertedLastBrl:
          (json['converted_last']?['brl'] ?? 0).toDouble(),
    );
  }
}
