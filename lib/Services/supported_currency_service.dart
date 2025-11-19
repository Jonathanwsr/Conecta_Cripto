import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/supported_currency_model.dart';

class SupportedCurrencyService {
  static const String _baseUrl =
      'https://api.coingecko.com/api/v3/simple/supported_vs_currencies';

  Future<List<SupportedCurrency>> getSupportedCurrencies() async {
    try {
      final url = Uri.parse(_baseUrl);
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((code) => SupportedCurrency.fromJson(code)).toList();
      } else {
        throw Exception('Erro ao buscar moedas suportadas (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Erro ao carregar moedas: $e');
    }
  }
}
