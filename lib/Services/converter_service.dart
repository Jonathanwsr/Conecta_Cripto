import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/converter_model.dart';

class ConverterService {
  static const String _baseUrl = 'https://api.coingecko.com/api/v3/simple/price';

  Future<ConversionResult> convert({
    required String from,
    required String to,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl?ids=$from&vs_currencies=$to');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data[from] != null && data[from][to] != null) {
          return ConversionResult.fromJson(from, to, data);
        } else {
          throw Exception('Conversão não disponível.');
        }
      } else {
        throw Exception('Erro ao buscar taxa de conversão (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Erro na conversão: $e');
    }
  }
}
