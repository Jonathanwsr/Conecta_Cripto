import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/market_chart_model.dart';

class MarketChartService {
  static const String baseUrl = 'https://api.coingecko.com/api/v3';


  static Future<MarketChartResponse> getMarketChart(String coinId, int days) async {
    final url = Uri.parse('$baseUrl/coins/$coinId/market_chart?vs_currency=usd&days=$days');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return MarketChartResponse.fromJson(data);
    } else {
      throw Exception('Erro ao buscar gráfico de $days dias: ${response.statusCode}');
    }
  }


  static Future<MarketChartResponse> getMarketChartByRange(
    String coinId,
    DateTime from,
    DateTime to,
  ) async {
    final fromTs = (from.millisecondsSinceEpoch / 1000).round();
    final toTs = (to.millisecondsSinceEpoch / 1000).round();

    final url = Uri.parse(
        '$baseUrl/coins/$coinId/market_chart/range?vs_currency=usd&from=$fromTs&to=$toTs');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return MarketChartResponse.fromJson(data);
    } else {
      throw Exception('Erro ao buscar gráfico no intervalo: ${response.statusCode}');
    }
  }
}
