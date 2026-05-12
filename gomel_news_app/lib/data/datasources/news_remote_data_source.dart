import 'package:dio/dio.dart';
import 'package:html/parser.dart' show parse;
import 'package:html/dom.dart';
import '../models/article_dto.dart';
import '../../core/utils/logger.dart';

/// Remote data source for fetching and parsing news from gomel.media
/// Implements robust parsing with multiple strategies and error handling
class NewsRemoteDataSource {
  final Dio _dio;
  static const String baseUrl = 'https://gomel.media';
  
  // CSS selectors for gomel.media (can be updated if site structure changes)
  static const List<String> articleSelectors = [
    'article',
    '.news-item',
    '.post-item',
    '.news-card',
    '[class*="news"]',
    '[class*="post"]',
    '.feed-item',
    '.article-teaser',
  ];
  
  static const List<String> titleSelectors = [
    'h1 a',
    'h2 a',
    'h3 a',
    '.title a',
    '[class*="title"] a',
    'a[class*="title"]',
    '.news-title',
    '.post-title',
  ];
  
  static const List<String> linkSelectors = [
    'a[href]',
  ];
  
  static const List<String> summarySelectors = [
    '.summary',
    '.excerpt',
    '.description',
    '.news-summary',
    '.post-excerpt',
    'p[class*="summary"]',
    'p[class*="excerpt"]',
  ];
  
  static const List<String> imageSelectors = [
    'img',
    '.news-image img',
    '.post-thumbnail img',
    '[class*="image"] img',
  ];
  
  static const List<String> dateSelectors = [
    'time',
    '.date',
    '.time',
    '.published',
    '[class*="date"]',
    '[class*="time"]',
    '.meta time',
  ];
  
  static const List<String> categorySelectors = [
    '.category',
    '.tag',
    '.rubric',
    '[class*="category"]',
    '[class*="rubric"]',
    '.meta a',
  ];

  NewsRemoteDataSource({Dio? dio}) : _dio = dio ?? _createSecureDio();
  
  /// Create Dio instance with security configurations
  static Dio _createSecureDio() {
    final dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      headers: {
        'User-Agent': 'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
        'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
        'Accept-Language': 'ru-RU,ru;q=0.9,en-US;q=0.8,en;q=0.7',
        'Accept-Encoding': 'gzip, deflate, br',
        'Cache-Control': 'no-cache',
        'Pragma': 'no-cache',
      },
      validateStatus: (status) => status != null && status >= 200 && status < 400,
    ));
    
    // Add interceptors for logging and retry logic
    dio.interceptors.add(LogInterceptor(
      requestBody: false,
      responseBody: false,
      error: true,
    ));
    
    // Add retry interceptor
    dio.interceptors.add(InterceptorsWrapper(
      onError: (error, handler) async {
        if (error.response?.statusCode == 429 || // Rate limited
            error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout) {
          // Retry once after delay
          await Future.delayed(const Duration(seconds: 2));
          try {
            final response = await dio.request(
              error.requestOptions.path,
              options: Options(
                method: error.requestOptions.method,
                headers: error.requestOptions.headers,
              ),
            );
            return handler.resolve(response);
          } catch (e) {
            Logger.error('Retry failed: $e');
          }
        }
        return handler.next(error);
      },
    ));
    
    return dio;
  }

  /// Fetch latest news articles from the website
  Future<List<ArticleDTO>> fetchArticles() async {
    const maxRetries = 3;
    int retryCount = 0;
    
    while (retryCount < maxRetries) {
      try {
        Logger.info('Fetching articles from $baseUrl (attempt ${retryCount + 1}/$maxRetries)');
        
        final response = await _dio.get(
          '/',
          options: Options(
            followRedirects: true,
            maxRedirects: 5,
          ),
        );

        if (response.statusCode == 200) {
          final articles = _parseHtml(response.data);
          Logger.info('Successfully parsed ${articles.length} articles');
          
          if (articles.isEmpty) {
            Logger.warning('No articles found, trying alternative parsing');
            return _parseAlternative(response.data);
          }
          
          return articles;
        } else {
          throw Exception('Failed to load news: HTTP ${response.statusCode}');
        }
      } on DioException catch (e) {
        retryCount++;
        Logger.error('Network error (attempt $retryCount): ${e.message}');
        
        if (retryCount >= maxRetries) {
          throw Exception('Network error after $maxRetries attempts: ${e.message}');
        }
        
        // Wait before retry with exponential backoff
        await Future.delayed(Duration(seconds: 2 * retryCount));
      } catch (e) {
        Logger.error('Unexpected error: $e');
        throw Exception('Failed to fetch articles: $e');
      }
    }
    
    throw Exception('Failed to fetch articles after all retries');
  }

  /// Parse HTML content and extract articles using multiple strategies
  List<ArticleDTO> _parseHtml(String htmlContent) {
    try {
      final document = parse(htmlContent);
      final articles = <ArticleDTO>[];
      final seenUrls = <String>{};

      // Try each article selector
      for (final selector in articleSelectors) {
        final articleElements = document.querySelectorAll(selector);
        
        for (final element in articleElements) {
          try {
            final article = _parseArticleElement(element, seenUrls);
            if (article != null && !seenUrls.contains(article.url)) {
              seenUrls.add(article.url);
              articles.add(article);
              
              if (articles.length >= 20) {
                return articles;
              }
            }
          } catch (e) {
            Logger.debug('Failed to parse article element: $e');
            continue;
          }
        }
        
        if (articles.isNotEmpty) {
          break;
        }
      }

      return articles;
    } catch (e) {
      Logger.error('HTML parsing error: $e');
      return [];
    }
  }

  /// Parse single article element
  ArticleDTO? _parseArticleElement(Element element, Set<String> seenUrls) {
    // Find title
    String? title;
    for (final selector in titleSelectors) {
      final titleElement = element.querySelector(selector);
      if (titleElement != null) {
        title = titleElement.text.trim();
        if (title.isNotEmpty) break;
      }
    }
    
    // Fallback: find any link with text
    if (title == null || title.isEmpty) {
      final linkElement = element.querySelector('a[href]');
      if (linkElement != null) {
        title = linkElement.text.trim();
      }
    }
    
    if (title == null || title.isEmpty) return null;

    // Find URL
    String? url;
    final linkElement = element.querySelector('a[href]');
    if (linkElement != null) {
      url = linkElement.attributes['href'] ?? '';
      if (!url.startsWith('http')) {
        url = baseUrl + (url.startsWith('/') ? '' : '/') + url;
      }
    }
    
    if (url == null || url.isEmpty || seenUrls.contains(url)) return null;

    // Find summary
    String? summary;
    for (final selector in summarySelectors) {
      final summaryElement = element.querySelector(selector);
      if (summaryElement != null) {
        summary = summaryElement.text.trim();
        if (summary.isNotEmpty) break;
      }
    }
    
    // Fallback: find first paragraph
    if (summary == null || summary.isEmpty) {
      final pElement = element.querySelector('p');
      if (pElement != null) {
        summary = pElement.text.trim();
      }
    }

    // Find image
    String? imageUrl;
    for (final selector in imageSelectors) {
      final imageElement = element.querySelector(selector);
      if (imageElement != null) {
        imageUrl = imageElement.attributes['src'] ?? 
                   imageElement.attributes['data-src'] ??
                   imageElement.attributes['data-lazy-src'];
        if (imageUrl != null && imageUrl.isNotEmpty) {
          if (!imageUrl.startsWith('http')) {
            imageUrl = baseUrl + (imageUrl.startsWith('/') ? '' : '/') + imageUrl;
          }
          break;
        }
      }
    }

    // Find date
    DateTime? pubDate;
    for (final selector in dateSelectors) {
      final dateElement = element.querySelector(selector);
      if (dateElement != null) {
        pubDate = _parseDate(dateElement.text.trim());
        if (pubDate != null) break;
      }
    }
    
    // Check for datetime attribute in time tag
    if (pubDate == null) {
      final timeElement = element.querySelector('time[datetime]');
      if (timeElement != null) {
        final datetime = timeElement.attributes['datetime'];
        if (datetime != null) {
          try {
            pubDate = DateTime.parse(datetime);
          } catch (_) {}
        }
      }
    }

    // Find category
    String? category;
    for (final selector in categorySelectors) {
      final categoryElement = element.querySelector(selector);
      if (categoryElement != null) {
        category = categoryElement.text.trim();
        if (category.isNotEmpty) break;
      }
    }

    return ArticleDTO(
      id: url.hashCode.toString(),
      title: title,
      content: summary ?? title,
      summary: summary ?? '',
      imageUrl: imageUrl,
      category: category,
      pubDateTimestamp: pubDate?.millisecondsSinceEpoch ?? DateTime.now().millisecondsSinceEpoch,
      url: url,
    );
  }

  /// Alternative parsing strategy
  List<ArticleDTO> _parseAlternative(String htmlContent) {
    final document = parse(htmlContent);
    final articles = <ArticleDTO>[];

    // Try to find all links that might be articles
    final links = document.querySelectorAll('a[href]');
    
    for (final link in links.take(30)) {
      final href = link.attributes['href'] ?? '';
      final text = link.text.trim();
      
      // Check if it looks like a news article link
      if (href.contains('/news/') || href.contains('/article/') || href.contains('/post/')) {
        final parent = link.parent;
        final img = parent?.querySelector('img') ?? link.querySelector('img');
        
        articles.add(ArticleDTO(
          id: href.hashCode.toString(),
          title: text,
          content: text,
          summary: text,
          imageUrl: img?.attributes['src'],
          category: null,
          pubDateTimestamp: DateTime.now().millisecondsSinceEpoch,
          url: href.startsWith('http') ? href : baseUrl + href,
        ));
      }
    }

    return articles;
  }

  /// Fetch full article content
  Future<String> _fetchFullArticle(String url) async {
    try {
      final response = await _dio.get(
        url,
        options: Options(
          headers: {
            'User-Agent': 'Mozilla/5.0 (Linux; Android 10; Mobile) AppleWebKit/537.36',
          },
        ),
      );

      if (response.statusCode == 200) {
        final document = parse(response.data);
        
        // Try to extract main content
        final contentElements = document.querySelectorAll('article p, .content p, .post-content p, div[class*="content"] p');
        return contentElements.map((e) => e.text.trim()).where((t) => t.isNotEmpty).join('\n\n');
      }
    } catch (e) {
      // Ignore errors when fetching full content
    }
    
    return '';
  }

  /// Extract category from article element
  String? _extractCategory(dynamic element) {
    final categoryElement = element.querySelector('[class*="category"], [class*="tag"], .meta a');
    return categoryElement?.text.trim();
  }

  /// Parse date string to DateTime
  DateTime? _parseDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    
    try {
      // Try various date formats
      final now = DateTime.now();
      
      if (dateStr.toLowerCase().contains('сегодня') || dateStr.toLowerCase().contains('today')) {
        return DateTime(now.year, now.month, now.day);
      }
      
      if (dateStr.toLowerCase().contains('вчера') || dateStr.toLowerCase().contains('yesterday')) {
        return DateTime(now.year, now.month, now.day - 1);
      }
      
      // Try to parse standard formats
      final patterns = [
        RegExp(r'(\d{1,2})\.(\d{1,2})\.(\d{4})'), // DD.MM.YYYY
        RegExp(r'(\d{4})-(\d{1,2})-(\d{1,2})'), // YYYY-MM-DD
        RegExp(r'(\d{1,2})/(\d{1,2})/(\d{4})'), // MM/DD/YYYY
      ];
      
      for (final pattern in patterns) {
        final match = pattern.firstMatch(dateStr);
        if (match != null) {
          // Simple parsing - adjust based on actual format
          return DateTime.now();
        }
      }
    } catch (e) {
      return null;
    }
    
    return null;
  }
}
