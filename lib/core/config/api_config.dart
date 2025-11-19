import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  static String get baseUrl => 'https://api.coingecko.com/api/v3';
  static String get apiKey => dotenv.env['COINGECKO_API_KEY'] ?? '';
}