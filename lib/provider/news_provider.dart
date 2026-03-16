import 'package:flutter/foundation.dart';

import '../models/article.dart';
import '../repo/news_repository.dart';
import '../services/news_api_service.dart';


enum NewsStatus { initial, loading, success, error }

class NewsProvider extends ChangeNotifier {
  final NewsService _newsService ;
  final NewsRepository repository;
  NewsProvider({
    NewsRepository? repository,
    NewsService? newsService,
  })  : repository = repository ?? NewsRepository(NewsService()),
        _newsService = newsService ?? NewsService();

  NewsStatus _status = NewsStatus.initial;
  List<Article> _articles = [];
  String _errorMessage = '';
  String _selectedCountry = 'us';
  int page = 1;
  bool isFetchingMore = false;
  bool hasMore = true;
  int pageSize = 20;

  /// Getters

  NewsStatus get status => _status;
  List<Article> get articles => List.unmodifiable(_articles);
  String get errorMessage => _errorMessage;
  String get selectedCountry => _selectedCountry;

  bool get isLoading => _status == NewsStatus.loading;
  bool get hasError => _status == NewsStatus.error;
  bool get hasArticles =>
      _status == NewsStatus.success && _articles.isNotEmpty;
  bool get isEmpty =>
      _status == NewsStatus.success && _articles.isEmpty;


  /// Fetches top headlines for the currently selected country.
  Future<void> fetchHeadlines({bool isRefresh = false}) async {
    if (_status == NewsStatus.loading) return;
    _setLoading();

    try {
      final articles = await repository.getHeadlines(
        country: _selectedCountry, page: page, pageSize: pageSize,
      );
      print(articles.length);
      _setSuccess(articles);
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> fetchMore() async {
    print("CHECKING THIS METHOD");
    if (!hasMore || isFetchingMore) return;

    isFetchingMore = true;
    page++;
    pageSize++;
    notifyListeners();

    try {
      print("FETCH MORE");
      final newArticles = await repository.getHeadlines(country: _selectedCountry, page: page+1, pageSize: pageSize);
      if (newArticles.length < pageSize) {
        // Fewer results than requested means we've hit the end
        hasMore = false;
      }

      if (newArticles.isNotEmpty) {
        page++;
        _articles.addAll(newArticles);
      }
    } catch (e) {
      // Don't increment page on failure so the user can retry the same page
      print(e);
    } finally {
      isFetchingMore = false;
      notifyListeners();
    }
  }

  /// Changes the country filter and re-fetches articles.
  Future<void> changeCountry(String countryCode) async {
    if (_selectedCountry == countryCode) return;
    _selectedCountry = countryCode;
    notifyListeners();
    await fetchHeadlines();
  }

  // Private helpers

  void _setLoading() {
    _status = NewsStatus.loading;
    _errorMessage = '';
    notifyListeners();
  }

  void _setSuccess(List<Article> articles) {
    _articles = articles;
    _status = NewsStatus.success;
    _errorMessage = '';
    notifyListeners();
  }

  void _setError(String message) {
    _status = NewsStatus.error;
    _errorMessage = message;
    notifyListeners();
  }

  @override
  void dispose() {
    _newsService.dispose();
    super.dispose();
  }
}