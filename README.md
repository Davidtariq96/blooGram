# NewsFlash 📰

A Flutter news reader app that fetches and displays top headlines from [NewsAPI](https://newsapi.org), featuring a clean dark UI, country filtering, pull-to-refresh, and a full article detail view.



## Setup Instructions

### Prerequisites

- Flutter SDK (latest stable) — 3.24.1 (I'm using fvm to manage different project flutter version)
- Dart SDK (comes bundled with Flutter version)
- A free [NewsAPI](https://newsapi.org/register) API key

### 1. Clone the repository

```bash
git clone https://github.com/Davidtariq96/flutter-assestment-david.git
cd bloomgram
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Configure your API key

Create a `.env` file in the **project root** (same level as `pubspec.yaml`):

```bash
touch .env
```

Add your NewsAPI key:

```
NEWS_API_KEY=your API KEY
```

> ⚠️ **Important:** The `.env` file is listed in `.gitignore` and was never be committed.

### 4. Run the app

```bash
# Check connected devices
flutter devices

# Run on a specific device (emulator or physical)
flutter run (if u are using fvm then - fvm flutter run)




## Architecture Explanation

### Pattern: Simple Layered Architecture

The project follows a **simple layered architecture** 

```
lib/
├─ main.dart                  # App entry point, Provider registration
├── config/
│   ├── app_config.dart        # API constants, country list, timeout config
│   └── app_theme.dart         # ThemeData, colours, typography
├── models/
│   └── article.dart           # Article, Source, NewsApiResponse data classes
├── services/
│   └── news_service.dart      # HTTP client, API calls, error mapping
├── providers/
│   └── news_provider.dart     # State management (ChangeNotifier)
├── screens/
│   ├── news_feed_screen.dart  # Screen 1 — article list
│   └── article_detail_screen.dart  # Screen 2 — article detail
├── widgets/
│   ├── article_card.dart      # Reusable article card
│   ├── country_selector.dart  # Country filter chip row
│   ├── loading_shimmer.dart   # Skeleton loading UI
│   ├── error_state_widget.dart
│   └── empty_state_widget.dart
└── utils/
    └── date_formatter.dart    # Relative + absolute date formatting
```

# State Management

### Solution: Provider (`provider` package)

**Why Provider?**

| Consideration | Reasoning |

| **App scope** | Two screens, one shared data source — Provider is perfectly sized for this.
| **Project complexity| The project is a fairly small project and provider is a quick state mgt tool in that usecase
| **Flutter-native** | Provider is the officially recommended lightweight solution for apps that don't need reactive streams or complex state graphs. |
| **Testability** | `ChangeNotifier` is easy to unit test: instantiate, call methods, assert on properties.
| **Team familiarity** | Provider has the largest Flutter community adoption, making the codebase approachable.

### How it's implemented

**Registration** (`main.dart`):
```dart
ChangeNotifierProvider(
  create: (_) => NewsProvider(),
  child: MaterialApp(...),
)
```
A single `NewsProvider` is registered at the root so both screens share the same state instance.

**`NewsProvider` (`providers/news_provider.dart`)**:
- Extends `ChangeNotifier`
- Holds: `_status` (enum), `_articles` (list), `_errorMessage` (string), `_selectedCountry` (string)
- Exposes computed getters: `isLoading`, `hasError`, `hasArticles`, `isEmpty`
- Actions: `fetchHeadlines()`, `changeCountry()` — both call `notifyListeners()` on state change

**Reading state** (in widgets):
```dart
// Rebuilds on any change
final provider = context.watch<NewsProvider>();

// One-shot action, no rebuild
context.read<NewsProvider>().fetchHeadlines();
```

**State enum** drives the UI via a Dart `switch` expression:
```dart
return switch (provider.status) {
  NewsStatus.initial || NewsStatus.loading => const LoadingShimmer(),
  NewsStatus.error   => ErrorStateWidget(...),
  NewsStatus.success when provider.isEmpty => EmptyStateWidget(...),
  NewsStatus.success => RefreshIndicator(child: ListView.builder(...)),
};
```
This exhaustive switch makes every UI state explicit and compiler-verified.

---

## Navigation

### Approach: `Navigator.push` with `MaterialPageRoute`

Flutter's built-in navigator is used directly. For a two-screen app there is no need for named routes, a router package, or `go_router`.

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => ArticleDetailScreen(article: article),
  ),
);
```

- The selected `Article` object is passed directly as a constructor parameter — no route arguments map or serialisation needed.
- Back navigation uses the default system/AppBar back button, which calls `Navigator.pop`.
- `SliverAppBar` on the detail screen provides a collapsing hero image with a pinned back button that is always accessible.




## License

MIT