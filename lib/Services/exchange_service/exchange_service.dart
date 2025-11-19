import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/exchange_model.dart';

class ExchangeService {
  static const String _baseUrl = 'https://api.coingecko.com/api/v3/exchanges';

  Future<List<Exchange>> getExchanges() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Exchange.fromJson(json)).toList();
      } else {
        throw Exception('Erro ao carregar exchanges (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Falha ao buscar exchanges: $e');
    }
  }
}
