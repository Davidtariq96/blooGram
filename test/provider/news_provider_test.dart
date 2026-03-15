import 'package:bloomgram/models/article.dart';
import 'package:bloomgram/models/source.dart';
import 'package:bloomgram/provider/news_provider.dart';
import 'package:bloomgram/repo/news_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';


class MockNewsRepository extends Mock implements NewsRepository {}

void main() {
  late MockNewsRepository mockRepository;
  late NewsProvider provider;

  setUp(() {
    mockRepository = MockNewsRepository();
    provider = NewsProvider(repository: mockRepository);
  });

  final mockArticles = [
    Article(
      title: "Flutter News",
      source: Source(name: "BBC"),
    ),
  ];

  test("initial state should be correct", () {
    expect(provider.status, NewsStatus.initial);
    expect(provider.articles, []);
    expect(provider.hasArticles, false);
  });

  test("fetchHeadlines success updates state and articles", () async {
    when(mockRepository.getHeadlines(
      country: "us",
      page: 1,
      pageSize: 10,
    )).thenAnswer((_) async => mockArticles);

    await provider.fetchHeadlines();

    expect(provider.status, NewsStatus.success);
    expect(provider.articles.length, 1);
    expect(provider.hasArticles, true);
  });

  test("fetchHeadlines failure updates error state", () async {
    when(mockRepository.getHeadlines(
      country: "us",
      page: 1,
      pageSize: 10,
    )).thenThrow(Exception("API Error"));

    await provider.fetchHeadlines();

    expect(provider.status, NewsStatus.error);
    expect(provider.hasError, true);
  });

  test("fetchMore should append articles and increment page", () async {
    when(mockRepository.getHeadlines(
      country: "us",
      page: 1,
      pageSize: 10,
    )).thenAnswer((_) async => mockArticles);

    when(mockRepository.getHeadlines(
      country: "us",
      page: 2,
      pageSize: 10,
    )).thenAnswer((_) async => mockArticles);

    await provider.fetchHeadlines();
    await provider.fetchMore();

    expect(provider.articles.length, 2);
    expect(provider.page, 2);
  });

  test("changeCountry should update country and fetch news", () async {
    when(mockRepository.getHeadlines(
      country: "ng",
      page: 1,
      pageSize: 10,
    )).thenAnswer((_) async => mockArticles);

    await provider.changeCountry("ng");

    expect(provider.selectedCountry, "ng");
    expect(provider.status, NewsStatus.success);
  });
}