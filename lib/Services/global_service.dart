import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/global_data_model.dart';

class GlobalService {
  static const String _baseUrl = 'https://api.coingecko.com/api/v3';

  Future<GlobalData?> fetchGlobalData() async {
    try {
      final url = Uri.parse('$_baseUrl/global');
      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception('Erro ao buscar dados globais (${response.statusCode})');
      }

      final data = json.decode(response.body);
      return GlobalData.fromJson(data);
    } catch (e) {
      print('Erro no GlobalService: $e');
      return null;
    }
  }
}
