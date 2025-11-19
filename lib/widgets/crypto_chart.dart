import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class CryptoChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const CryptoChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final spots = data
        .map((e) => FlSpot(
              e['time'].millisecondsSinceEpoch.toDouble(),
              e['price'].toDouble(),
            ))
        .toList();

    final minY = data.map((e) => e['price'] as double).reduce((a, b) => a < b ? a : b);
    final maxY = data.map((e) => e['price'] as double).reduce((a, b) => a > b ? a : b);

    return Container(
      height: 250,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, Colors.grey[100]!],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: LineChart(
        LineChartData(
          minY: minY * 0.98,
          maxY: maxY * 1.02,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(
              color: Colors.grey[300],
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(show: false),
          lineBarsData: [
            LineChartBarData(
              isCurved: true,
              spots: spots,
              color: Colors.black,
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.2), Colors.transparent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              barWidth: 3,
              dotData: FlDotData(show: false),
            ),
          ],
        ),
      ),
    );
  }
}
