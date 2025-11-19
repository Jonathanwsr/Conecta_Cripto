class OhlcData {
  final DateTime time;
  final double open;
  final double high;
  final double low;
  final double close;

  OhlcData({
    required this.time,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
  });

  factory OhlcData.fromList(List<dynamic> data) {
    return OhlcData(
      time: DateTime.fromMillisecondsSinceEpoch(data[0]),
      open: (data[1] ?? 0).toDouble(),
      high: (data[2] ?? 0).toDouble(),
      low: (data[3] ?? 0).toDouble(),
      close: (data[4] ?? 0).toDouble(),
    );
  }
}
