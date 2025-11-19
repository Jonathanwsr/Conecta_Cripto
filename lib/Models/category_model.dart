class CryptoCategory {
  final String id;
  final String name;
  final double marketCap;
  final double volume24h;
  final double marketCapChange24h;
  final String top3Coins;
  final String? image;

  CryptoCategory({
    required this.id,
    required this.name,
    required this.marketCap,
    required this.volume24h,
    required this.marketCapChange24h,
    required this.top3Coins,
    this.image,
  });

  factory CryptoCategory.fromJson(Map<String, dynamic> json) {
    return CryptoCategory(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      marketCap: (json['market_cap'] ?? 0).toDouble(),
      volume24h: (json['volume_24h'] ?? 0).toDouble(),
      marketCapChange24h: (json['market_cap_change_24h'] ?? 0).toDouble(),
      top3Coins: (json['top_3_coins'] as List?)?.join(', ') ?? '',
      
      image: json['image'],
    );
  }
}