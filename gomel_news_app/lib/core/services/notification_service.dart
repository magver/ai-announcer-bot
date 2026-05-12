import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/news_remote_data_source.dart';
import '../../core/utils/logger.dart';

/// Service for managing push notifications and background tasks
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  /// Initialize notification service
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Initialize local notifications
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions
    await _requestPermissions();

    _isInitialized = true;
    Logger.info('Notification service initialized');
  }

  /// Request notification permissions
  Future<void> _requestPermissions() async {
    // Android 13+ requires explicit permission request
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }

    // iOS permissions
    final iosPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    
    if (iosPlugin != null) {
      await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  /// Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    Logger.info('Notification tapped: ${response.payload}');
    // Navigate to the article - this would be handled by the app's navigation system
    // For now, we just log the event
  }

  /// Show a local notification for a new article
  Future<void> showNewArticleNotification({
    required String title,
    required String body,
    required String articleId,
    String? imageUrl,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    const androidDetails = AndroidNotificationDetails(
      'new_articles_channel',
      'Новые статьи',
      channelDescription: 'Уведомления о новых статьях',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      styleInformation: BigPictureStyleInformation(
        DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        largeIcon: DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
        contentTitle: title,
        summaryText: body.length > 100 ? '${body.substring(0, 100)}...' : body,
      ),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.show(
      articleId.hashCode,
      title,
      body,
      details,
      payload: articleId,
    );

    Logger.info('Notification shown: $title');
  }

  /// Cancel a specific notification
  Future<void> cancelNotification(int id) async {
    await _localNotifications.cancel(id);
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _localNotifications.cancelAll();
  }

  /// Register background task for checking new articles
  Future<void> registerBackgroundTask() async {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false, // Set to false in production
    );

    // Check for new articles every hour
    await Workmanager().registerPeriodicTask(
      'check_new_articles',
      'checkNewArticles',
      frequency: const Duration(hours: 1),
      constraints: Constraints(
        networkType: NetworkType.connected,
        requiresBatteryNotLow: true,
      ),
    );

    Logger.info('Background task registered');
  }

  /// Unregister background task
  Future<void> unregisterBackgroundTask() async {
    await Workmanager().cancelByUniqueName('check_new_articles');
    Logger.info('Background task unregistered');
  }

  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('notifications_enabled') ?? true;
  }

  /// Set notification preference
  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', enabled);
    
    if (enabled) {
      await registerBackgroundTask();
    } else {
      await unregisterBackgroundTask();
    }
  }
}

/// Background task callback - must be top-level function
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    Logger.info('Background task executed: $task');
    
    try {
      final remoteDataSource = NewsRemoteDataSource();
      final articles = await remoteDataSource.fetchArticles();
      
      if (articles.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        final lastArticleId = prefs.getString('last_article_id');
        
        // Check if there are new articles
        final latestArticleId = articles.first.id;
        
        if (lastArticleId != latestArticleId) {
          // Show notification for new article
          final notificationService = NotificationService();
          await notificationService.showNewArticleNotification(
            title: articles.first.title,
            body: articles.first.summary,
            articleId: articles.first.id,
          );
          
          // Update last article ID
          await prefs.setString('last_article_id', latestArticleId);
          
          Logger.info('New article detected: ${articles.first.title}');
        }
      }
      
      return Future.value(true);
    } catch (e) {
      Logger.error('Background task failed: $e');
      return Future.value(false);
    }
  });
}
