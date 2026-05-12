import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'presentation/bloc/news_feed_bloc.dart';
import 'presentation/theme/app_theme.dart';
import 'data/datasources/news_remote_data_source.dart';
import 'data/datasources/news_local_data_source.dart';
import 'data/repositories/news_repository_impl.dart';
import 'core/services/notification_service.dart';
import 'core/utils/logger.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  
  // Initialize notification service
  final notificationService = NotificationService();
  await notificationService.initialize();
  
  // Register background task if notifications are enabled
  final notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
  if (notificationsEnabled) {
    await notificationService.registerBackgroundTask();
  }
  
  // Set logger debug mode based on build type
  Logger.setDebug(true); // Set to false in production
  
  Logger.info('Application started');
  
  runApp(MyApp(prefs: prefs, notificationService: notificationService));
}

class MyApp extends StatelessWidget {
  final SharedPreferences prefs;
  final NotificationService notificationService;

  const MyApp({
    Key? key, 
    required this.prefs,
    required this.notificationService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => NewsFeedBloc(
            repository: NewsRepositoryImpl(
              remoteDataSource: NewsRemoteDataSource(),
              localDataSource: NewsLocalDataSource(prefs),
            ),
          )..add(const LoadNewsFeed()),
        ),
      ],
      child: ConsumerThemePreference(
        prefs: prefs,
        builder: (context, isDarkMode) {
          return MaterialApp(
            title: 'Сильные Новости',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: MainScreen(prefs: prefs),
          );
        },
      ),
    );
  }
}

/// Helper widget to consume theme preference
class ConsumerThemePreference extends StatefulWidget {
  final SharedPreferences prefs;
  final Widget Function(BuildContext context, bool isDarkMode) builder;

  const ConsumerThemePreference({
    Key? key,
    required this.prefs,
    required this.builder,
  }) : super(key: key);

  @override
  State<ConsumerThemePreference> createState() => _ConsumerThemePreferenceState();
}

class _ConsumerThemePreferenceState extends State<ConsumerThemePreference> {
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  void _loadThemePreference() {
    setState(() {
      _isDarkMode = widget.prefs.getBool('dark_mode') ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _isDarkMode);
  }
}

/// Main screen with bottom navigation
class MainScreen extends StatefulWidget {
  final SharedPreferences prefs;

  const MainScreen({Key? key, required this.prefs}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    _screens.addAll([
      NewsFeedScreen(prefs: widget.prefs),
      SearchScreen(prefs: widget.prefs),
      FavoritesScreen(prefs: widget.prefs),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).primaryColor,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Лента',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Поиск',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: 'Избранное',
          ),
        ],
      ),
    );
  }
}
