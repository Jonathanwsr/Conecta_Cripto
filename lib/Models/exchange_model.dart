class Exchange {
  final String id;
  final String name;
  final String? description;
  final String? country;
  final String? url;
  final int? yearEstablished;
  final double? tradeVolume24hBtc;
  final String? image;

  Exchange({
    required this.id,
    required this.name,
    this.description,
    this.country,
    this.url,
    this.yearEstablished,
    this.tradeVolume24hBtc,
    this.image,
  });

  factory Exchange.fromJson(Map<String, dynamic> json) {
    return Exchange(
      id: json['id'] ?? '',
      name: json['name'] ?? 'Desconhecido',
      description: json['description'] ?? '',
      country: json['country'] ?? 'N/A',
      url: json['url'] ?? '',
      yearEstablished: json['year_established'],
      tradeVolume24hBtc: (json['trade_volume_24h_btc'] is num)
          ? json['trade_volume_24h_btc'].toDouble()
          : null,
      image: json['image'] ?? json['logo'] ?? '',
    );
  }
}
