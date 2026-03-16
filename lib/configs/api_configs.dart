import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  AppConfig._();
  static const String baseUrl = "https://newsapi.org/v2";
  static String get apiKey => dotenv.env['NEWS_API_KEY'] ?? '';


  static const String topHeadlinesEndpoint = '/top-headlines';

  static const Duration requestTimeout = Duration(seconds: 60);

  static const List<Map<String, String>> availableCountries = [
    {'code': 'us', 'name': 'United States', 'flag': '🇺🇸'},
    {'code': 'ng', 'name': 'Nigeria', 'flag': '🇳🇬'},
  ];

  static const int articlesPerPage = 20;
}