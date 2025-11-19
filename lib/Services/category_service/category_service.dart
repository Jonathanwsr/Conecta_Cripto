import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/category_model.dart';

class CategoryService {
  static const String _baseUrl = 'https://api.coingecko.com/api/v3';

  Future<List<CryptoCategory>> fetchCategories() async {
    try {
      final url = Uri.parse('$_baseUrl/coins/categories');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((e) => CryptoCategory.fromJson(e)).toList();
      } else {
        throw Exception('Erro ao buscar categorias (${response.statusCode})');
      }
    } catch (e) {
      print('Erro no CategoryService: $e');
      return [];
    }
  }
}
