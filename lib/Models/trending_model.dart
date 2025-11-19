class TrendingCoin {
  final String id;
  final String name;
  final String symbol;
  final String thumb;
  final double? priceBtc;
  final int? marketCapRank;

  TrendingCoin({
    required this.id,
    required this.name,
    required this.symbol,
    required this.thumb,
    this.priceBtc,
    this.marketCapRank,
  });

  factory TrendingCoin.fromJson(Map<String, dynamic> json) {
    final item = json['item'] ?? {};
    return TrendingCoin(
      id: item['id'] ?? '',
      name: item['name'] ?? '',
      symbol: item['symbol'] ?? '',
      thumb: item['thumb'] ?? '',
      priceBtc: (item['price_btc'] is num) ? item['price_btc'].toDouble() : null,
      marketCapRank: item['market_cap_rank'],
    );
  }
}
