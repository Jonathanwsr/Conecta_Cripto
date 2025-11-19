import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/trending_model.dart';

class TrendingService {
  static const String _url = 'https://api.coingecko.com/api/v3/search/trending';

  Future<List<TrendingCoin>> getTrendingCoins() async {
    try {
      final response = await http.get(Uri.parse(_url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> coins = data['coins'] ?? [];
        return coins.map((c) => TrendingCoin.fromJson(c)).toList();
      } else {
        throw Exception('Erro ao buscar tendências (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Falha ao carregar tendências: $e');
    }
  }
}
