import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../configs/api_configs.dart';
import '../models/article.dart';

/// Custom exceptions for the NewsAPI service.
class NewsApiException implements Exception {
  final String message;
  final int? statusCode;

  const NewsApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class NetworkException extends NewsApiException {
  const NetworkException(super.message);
}

class RateLimitException extends NewsApiException {
  const RateLimitException()
      : super('Rate limit reached. Please try again later.', statusCode: 429);
}

class InvalidApiKeyException extends NewsApiException {
  const InvalidApiKeyException()
      : super('Invalid API key. Please check your configuration.',
      statusCode: 401);
}

class NewsService {
  final http.Client _client;

  NewsService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Article>> fetchTopHeadlines({
    required String country,
    required int page,
    int pageSize = AppConfig.articlesPerPage,
  }) async {
    final apiKey = AppConfig.apiKey;
    print("object oriented");

    if (apiKey.isEmpty) {
      throw const NewsApiException(
        'API key is not configured. Please add your NewsAPI key to the .env file.',
      );
    }
    print("$country here agaihsjhsj $page ------$pageSize");
    final uri = Uri.parse(
      '${AppConfig.baseUrl}${AppConfig.topHeadlinesEndpoint}',
    ).replace(queryParameters: {
      'country': country,
      'pageSize': pageSize.toString(),
      'apiKey': apiKey,
      "page":page.toString()
    });
    try {
      final response = await _client.get(uri).timeout(AppConfig.requestTimeout);

      return _handleResponse(response);
    } on SocketException {
      throw const NetworkException(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException catch (e) {
      throw NetworkException('Connection error: ${e.message}');
    } on NewsApiException {
      rethrow;
    } catch (e) {
      print("$e the error nature");
      if (e.toString().contains('TimeoutException')) {
        throw const NetworkException(
          'Request timed out. Please try again.',
        );
      }
      throw NewsApiException('An unexpected error occurred: $e');
    }
  }

  List<Article> _handleResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:

        final json = jsonDecode(response.body);
        print("${response.body}WAS SUCCESSFULkbhbhjbhjb");
        final List articles = json['articles'];

        return articles.map((e) => Article.fromJson(e)).toList();

      case 401:
        throw const InvalidApiKeyException();

      case 429:
        throw const RateLimitException();

      case 404:
        throw const NewsApiException('Requested resource not found.',
            statusCode: 404);

      case >= 500:
        throw NewsApiException(
          'NewsAPI server error (${response.statusCode}). Please try again later.',
          statusCode: response.statusCode,
        );

      default:
        throw NewsApiException(
          'Unexpected response (${response.statusCode}).',
          statusCode: response.statusCode,
        );
    }
  }

  void dispose() => _client.close();
}