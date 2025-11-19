import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../Models/news_model.dart';

class NewsService {
  static const String _baseUrl = 'https://api.coingecko.com/api/v3';

  Future<List<CryptoNews>> fetchCryptoNews(String coinId) async {
    try {
      
      if (coinId == 'all') {
        final url = Uri.parse('$_baseUrl/status_updates?per_page=50&page=1');
        final response = await http.get(url);

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final List updates = data['status_updates'] ?? [];
          return updates.map((e) => CryptoNews.fromJson(e)).toList();
        }


        return [
          CryptoNews(
            title: 'Sem notícias gerais disponíveis',
            description: 'A CoinGecko não retornou atualizações recentes.',
            projectName: '',
            user: 'Sistema',
            createdAt: DateTime.now().toIso8601String(),
            projectImage: null,
            articleUrl: null,
          ),
        ];
      }


      final url = Uri.parse('$_baseUrl/coins/$coinId/status_updates');
      final response = await http.get(url);

      if (response.statusCode == 404) {
       
        return [
          CryptoNews(
            title: 'Sem notícias disponíveis',
            description:
                'A cripto não tem notícias disponíveis. Obrigado por tentar.',
            projectName: coinId.toUpperCase(),
            user: 'Sistema',
            createdAt: DateTime.now().toIso8601String(),
            projectImage: null,
            articleUrl: null,
          ),
        ];
      }

      if (response.statusCode != 200) {
        throw Exception('Erro ao buscar notícias (${response.statusCode})');
      }

      final data = json.decode(response.body);
      final List updates = data['status_updates'] ?? [];

      if (updates.isEmpty) {
       
        return [
          CryptoNews(
            title: 'Sem notícias disponíveis',
            description:
                'A cripto não tem notícias disponíveis. Obrigado por tentar.',
            projectName: coinId.toUpperCase(),
            user: 'Sistema',
            createdAt: DateTime.now().toIso8601String(),
            projectImage: null,
            articleUrl: null,
          ),
        ];
      }

      return updates.map((e) => CryptoNews.fromJson(e)).toList();
    } catch (e) {
      print('Erro no NewsService: $e');

      
      return [
        CryptoNews(
          title: 'Sem notícias disponíveis',
          description:
              'A cripto não tem notícias disponíveis. Obrigado por tentar.',
          projectName: coinId.toUpperCase(),
          user: 'Sistema',
          createdAt: DateTime.now().toIso8601String(),
          projectImage: null,
          articleUrl: null,
        ),
      ];
    }
  }
}