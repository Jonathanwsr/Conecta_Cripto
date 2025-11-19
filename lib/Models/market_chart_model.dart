class MarketChartData {
  final DateTime time;
  final double price;

  MarketChartData({
    required this.time,
    required this.price,
  });

  factory MarketChartData.fromList(List<dynamic> data) {
    return MarketChartData(
      time: DateTime.fromMillisecondsSinceEpoch(data[0]),
      price: (data[1] as num).toDouble(),
    );
  }
}

class MarketChartResponse {
  final List<MarketChartData> prices;

  MarketChartResponse({required this.prices});

  factory MarketChartResponse.fromJson(Map<String, dynamic> json) {
    final List<dynamic> pricesData = json['prices'] ?? [];
    final prices = pricesData.map((e) => MarketChartData.fromList(e)).toList();
    return MarketChartResponse(prices: prices);
  }
}
