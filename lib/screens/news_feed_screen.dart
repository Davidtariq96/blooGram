import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/news_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/country_selector.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import '../widgets/news_card.dart';
import '../widgets/shimmer_card.dart';
import 'article_detail_screen.dart';

class NewsFeedScreen extends StatefulWidget {
  const NewsFeedScreen({super.key});

  @override
  State<NewsFeedScreen> createState() => _NewsFeedScreenState();
}

class _NewsFeedScreenState extends State<NewsFeedScreen> {

  late ScrollController _scrollController;
  @override
  void initState() {
    super.initState();
    // Fetch articles on first load .
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NewsProvider>().fetchHeadlines();
    });
    _scrollController = ScrollController();

    _scrollController.addListener(() {
      if( _scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        print("END OF SCROLL");
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.read<NewsProvider>().fetchMore();
        });

      }
    });
  }

  Future<void> _onRefresh() async {
    await context.read<NewsProvider>().fetchHeadlines(isRefresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.accentColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.newspaper_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Text('NewsFlash'),
          ],
        ),
        actions: [
          _RefreshButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CountrySelector(),
          const Divider(height: 1),
          Expanded(child: _NewsFeedBody(onRefresh: _onRefresh, controller: _scrollController,)),
        ],
      ),
    );
  }
}

class _RefreshButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<NewsProvider>().isLoading;

    return IconButton(
      onPressed: isLoading
          ? (){
        print("IM LOADING");
      } : () {
        print("FECTHING CURENT");
        context.read<NewsProvider>().fetchHeadlines(isRefresh: true);},
      icon: isLoading
          ? const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppTheme.accentColor,
        ),
      )
          : const Icon(Icons.refresh_rounded),
      tooltip: 'Refresh',
    );
  }
}

class _NewsFeedBody extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final ScrollController controller;

  const _NewsFeedBody({required this.onRefresh, required this.controller});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NewsProvider>();

    return switch (provider.status) {
      NewsStatus.initial || NewsStatus.loading => const LoadingShimmer(),
      NewsStatus.error => ErrorStateWidget(
        message: provider.errorMessage,
        onRetry: () => context.read<NewsProvider>().fetchHeadlines(),
      ),
      NewsStatus.success when provider.isEmpty =>
          EmptyStateWidget(onRefresh: onRefresh),
      NewsStatus.success => RefreshIndicator(
        onRefresh: onRefresh,
        color: AppTheme.accentColor,
        backgroundColor: AppTheme.surfaceColor,
        child: ListView.builder(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(top: 8, bottom: 24),
          itemCount: provider.articles.length,
          itemBuilder: (context, index) {
            final article = provider.articles[index];
            return ArticleCard(
              article: article,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ArticleDetailScreen(article: article),
                ),
              ),
            );
          },
        ),
      ),
    };
  }
}