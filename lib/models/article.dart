import 'source.dart';

class Article {
  final String? author;
  final String title;
  final String? description;
  final String? url;
  final String? urlToImage;
  final DateTime? publishedAt;
  final Source source;
  final String? content;

  Article({
    required this.title,
    required this.source,
    this.author,
    this.description,
    this.url,
    this.urlToImage,
    this.publishedAt,
    this.content
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      title: json['title'] ?? '',
      author: json['author'],
      description: json['description'],
      url: json['url'],
      urlToImage: json['urlToImage'],
      publishedAt: json['publishedAt'] != null
          ? DateTime.parse(json['publishedAt'])
          : null,
      source: Source.fromJson(json['source']),
      content: json["content"]
    );
  }

  String get displayAuthor {
    if (author == null || author!.trim().isEmpty) return 'Unknown Author';
    return author!;
  }

  String get displayDescription {
    if (description == null || description!.trim().isEmpty) {
      return 'No description available for this article.';
    }
    return description!;
  }

  String get displayContent {
    if (content == null || content!.trim().isEmpty) return displayDescription;
    // NewsAPI truncates content and appends "[+NNNN chars]" — strip it
    final truncationPattern = RegExp(r'\s*\[\+\d+ chars\]$');
    return content!.replaceAll(truncationPattern, '').trim();
  }
  bool get hasImage =>
      urlToImage != null &&
          urlToImage!.isNotEmpty &&
          urlToImage!.startsWith('http');
}

