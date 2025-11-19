import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/ticker_model.dart';

class TickerService {
  static const String _baseUrl = 'https://api.coingecko.com/api/v3/coins';

  Future<List<MarketTicker>> getTickers(String coinId) async {
    final url = Uri.parse('$_baseUrl/$coinId/tickers');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final tickers = data['tickers'] as List<dynamic>;

      return tickers.map((t) => MarketTicker.fromJson(t)).toList();
    } else {
      throw Exception(
          'Erro ao buscar tickers (${response.statusCode}) para $coinId');
    }
  }
}
