class GlobalData {
  final double totalMarketCapUsd;
  final double totalVolumeUsd;
  final double btcDominance;
  final double ethDominance;
  final int activeCryptocurrencies;
  final int markets;
  final double marketCapChangePercentage24hUsd;

  GlobalData({
    required this.totalMarketCapUsd,
    required this.totalVolumeUsd,
    required this.btcDominance,
    required this.ethDominance,
    required this.activeCryptocurrencies,
    required this.markets,
    required this.marketCapChangePercentage24hUsd,
  });

  factory GlobalData.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};
    final marketCap = data['total_market_cap'] ?? {};
    final totalVolume = data['total_volume'] ?? {};
    final marketCapPercentage = data['market_cap_percentage'] ?? {};

    return GlobalData(
      totalMarketCapUsd: (marketCap['usd'] ?? 0).toDouble(),
      totalVolumeUsd: (totalVolume['usd'] ?? 0).toDouble(),
      btcDominance: (marketCapPercentage['btc'] ?? 0).toDouble(),
      ethDominance: (marketCapPercentage['eth'] ?? 0).toDouble(),
      activeCryptocurrencies: (data['active_cryptocurrencies'] ?? 0).toInt(),
      markets: (data['markets'] ?? 0).toInt(),
      marketCapChangePercentage24hUsd:
          (data['market_cap_change_percentage_24h_usd'] ?? 0).toDouble(),
    );
  }
}
