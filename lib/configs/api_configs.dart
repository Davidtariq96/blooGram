import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  AppConfig._();
  static String get baseUrl => dotenv.env['BASE_URL']??"";// "https://newsapi.org/v2";
  static String get apiKey => dotenv.env['NEWS_API_KEY'] ?? '';


  static const String topHeadlinesEndpoint = '/top-headlines';

  static const Duration requestTimeout = Duration(seconds: 60);

  static const List<Map<String, String>> availableCountries = [
    {'code': 'us', 'name': 'United States', 'flag': '🇺🇸'},
    {'code': 'ng', 'name': 'Nigeria', 'flag': '🇳🇬'},
    // {'code': 'gb', 'name': 'United Kingdom', 'flag': "🇬🇧"},

  ];

  static const int articlesPerPage = 20;
}