import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/ohlc_model.dart';

class OhlcService {
  static const String _baseUrl = 'https://api.coingecko.com/api/v3/coins';

  Future<List<OhlcData>> fetchOhlc({
    required String coinId,
    required String days,
  }) async {
    final url = Uri.parse('$_baseUrl/$coinId/ohlc?vs_currency=usd&days=$days');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = json.decode(response.body);
      return jsonData.map((item) => OhlcData.fromList(item)).toList();
    } else {
      throw Exception('Erro ao buscar dados OHLC (${response.statusCode})');
    }
  }
}
