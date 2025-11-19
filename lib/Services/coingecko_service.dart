import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/config/api_config.dart';
import '../models/crypto_detail_model.dart';
import '../models/coin_model.dart'; 

class CoinGeckoService {
  static const String _baseUrl = 'https://api.coingecko.com/api/v3';
  final _firestore = FirebaseFirestore.instance;

 
  Future<List<Coin>> getTopCoins({int perPage = 10}) async {
    final url = Uri.parse(
      '$_baseUrl/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=$perPage&page=1',
    );

    final response = await http.get(url);
    if (response.statusCode != 200) {
      throw Exception('Erro ao buscar moedas principais');
    }

    final List<dynamic> data = json.decode(response.body);
    return data.map((coin) => Coin.fromJson(coin)).toList();
  }

  
  Future<List<CryptoDetail>> fetchAllCoins({int page = 1, int perPage = 20}) async {
    final url = Uri.parse(
      '$_baseUrl/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=$perPage&page=$page',
    );

    final response = await http.get(url);
    if (response.statusCode != 200) throw Exception('Erro ao buscar moedas');

    final List data = json.decode(response.body);
    return data.map((coin) {
      return CryptoDetail(
        id: coin['id'],
        name: coin['name'],
        symbol: coin['symbol'],
        currentPrice: (coin['current_price'] ?? 0).toDouble(),
        marketCap: (coin['market_cap'] ?? 0).toDouble(),
        totalVolume: (coin['total_volume'] ?? 0).toDouble(),
        change1h: 0,
        change24h: (coin['price_change_percentage_24h'] ?? 0).toDouble(),
        change7d: 0,
        homepage: '',
        twitter: '',
        reddit: '',
        github: '',
        image: coin['image'] ?? '',
      );
    }).toList();
  }

  
  Future<CryptoDetail> fetchCryptoDetail(String id) async {
    final url = Uri.parse(
      '$_baseUrl/coins/$id?localization=false&tickers=false&market_data=true&community_data=true&developer_data=true',
    );
    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Erro ao buscar detalhes da moeda');
    }

    final Map<String, dynamic> data = json.decode(response.body);
    return CryptoDetail.fromJson(data);
  }

  
  Future<List<Map<String, dynamic>>> fetchMarketChart(String id) async {
    final url = Uri.parse('$_baseUrl/coins/$id/market_chart?vs_currency=usd&days=7');
    final response = await http.get(url);

    if (response.statusCode != 200) throw Exception('Erro ao buscar gráfico');

    final Map<String, dynamic> data = json.decode(response.body);
    final List prices = data['prices'] ?? [];

    return prices
        .map((p) => {
              'time': DateTime.fromMillisecondsSinceEpoch(p[0]),
              'price': (p[1] ?? 0).toDouble(),
            })
        .toList();
  }
}
