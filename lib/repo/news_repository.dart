import '../models/article.dart';
import '../services/news_api_service.dart';

class NewsRepository {
  final NewsService apiService;

  final Map<String, List<Article>> _cache = {};

  NewsRepository(this.apiService);

  Future<List<Article>> getHeadlines(
      {required String country, required int page, required int pageSize}) async {
    final cacheKey = "$country-$page";

    // if (_cache.containsKey(cacheKey)) {
    //
    //   return _cache[cacheKey]!;
    // }

    final articles =
    await apiService.fetchTopHeadlines(country: country, page: page,pageSize: pageSize);

    _cache[cacheKey] = articles;

    return articles;
  }
}