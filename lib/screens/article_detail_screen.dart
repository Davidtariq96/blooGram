import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/article.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';

class ArticleDetailScreen extends StatelessWidget {
  final Article article;

  const ArticleDetailScreen({super.key, required this.article});

  Future<void> _launchUrl(BuildContext context) async {
    final uri = Uri.tryParse(article.url??"");
    if (uri == null || article.url!.isEmpty) {
      _showSnackBar(context, 'No URL available for this article.');
      return;
    }

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && context.mounted) {
        _showSnackBar(context, 'Could not open the article in your browser.');
      }
    } catch (_) {
      if (context.mounted) {
        _showSnackBar(context, 'Could not open the article in your browser.');
      }
    }
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.surfaceColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _DetailAppBar(article: article),
          SliverToBoxAdapter(
            child: _DetailBody(article: article, onOpenUrl: () => _launchUrl(context)),
          ),
        ],
      ),
    );
  }
}

class _DetailAppBar extends StatelessWidget {
  final Article article;

  const _DetailAppBar({required this.article});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: article.hasImage ? 300 : 80,
      pinned: true,
      stretch: true,
      backgroundColor: AppTheme.primaryColor,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: CircleAvatar(
          backgroundColor: AppTheme.primaryColor.withOpacity(0.8),
          child: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            color: AppTheme.textPrimary,
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.blurBackground,
        ],
        background: article.hasImage
            ? _HeroImage(imageUrl: article.urlToImage!)
            : Container(color: AppTheme.primaryColor),
      ),
    );
  }
}

class _HeroImage extends StatelessWidget {
  final String imageUrl;

  const _HeroImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CachedNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          placeholder: (context, url) => Shimmer.fromColors(
            baseColor: AppTheme.shimmerBase,
            highlightColor: AppTheme.shimmerHighlight,
            child: Container(color: AppTheme.shimmerBase),
          ),
          errorWidget: (context, url, error) => Container(
            color: AppTheme.cardColor,
            child: const Icon(
              Icons.broken_image_rounded,
              color: AppTheme.textSecondary,
              size: 48,
            ),
          ),
        ),
        // Gradient overlay for readability
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                AppTheme.primaryColor.withOpacity(0.8),
              ],
              stops: const [0.5, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailBody extends StatelessWidget {
  final Article article;
  final VoidCallback onOpenUrl;

  const _DetailBody({required this.article, required this.onOpenUrl});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Source badge + date
          Row(
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.accentColor.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.rss_feed_rounded,
                      size: 12,
                      color: AppTheme.accentColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      article.source.name??"",
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppTheme.accentColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                DateFormatter.format(article.publishedAt ??DateTime.now()),
                style: theme.textTheme.labelSmall,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Title
          Text(
            article.title,
            style: theme.textTheme.headlineMedium,
          ),

          const SizedBox(height: 16),

          // Author + absolute date
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.dividerColor),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: AppTheme.cardColor,
                  child: const Icon(
                    Icons.person_rounded,
                    color: AppTheme.textSecondary,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        article.displayAuthor,
                        style: theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        DateFormatter.formatAbsolute(article.publishedAt??DateTime.now()),
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Description
          Text(
            article.displayDescription,
            style: theme.textTheme.bodyLarge,
          ),

          // Content (if different from description)
          if (article.content != null &&
              article.content!.isNotEmpty &&
              article.displayContent != article.displayDescription) ...[
            const SizedBox(height: 16),
            Text(
              article.displayContent,
              style: theme.textTheme.bodyLarge,
            ),
          ],

          const SizedBox(height: 32),

          // Read full article button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onOpenUrl,
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: const Text('Read Full Article'),
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}