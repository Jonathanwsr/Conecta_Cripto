import 'dart:convert';
import 'package:http/http.dart' as http;

class SearchService {
  static const String baseUrl = 'https://api.coingecko.com/api/v3';

  Future<List<Map<String, dynamic>>> searchCoins({
    required String query,
    required int page,
    int perPage = 10,
  }) async {
    if (query.isEmpty) return [];

    final url = Uri.parse('$baseUrl/search?query=$query');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List coins = data['coins'] ?? [];

    
      final startIndex = (page - 1) * perPage;
      final endIndex = startIndex + perPage;

      return coins
          .skip(startIndex)
          .take(perPage)
          .map<Map<String, dynamic>>((coin) => {
                'id': coin['id'],
                'name': coin['name'],
                'symbol': coin['symbol'],
                'thumb': coin['thumb'],
              })
          .toList();
    } else {
      throw Exception('Falha ao buscar moedas: ${response.statusCode}');
    }
  }
}
