import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../presentation/screens/news_feed_screen.dart';
import '../presentation/screens/search_screen.dart';
import '../presentation/screens/favorites_screen.dart';

/// Main app router configuration
class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      // Main shell with bottom navigation
      ShellRoute(
        builder: (context, state, child) {
          return MainNavigationShell(child: child);
        },
        routes: [
          // Home/Feed route
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: NewsFeedScreen(),
            ),
          ),
          // Search route
          GoRoute(
            path: '/search',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SearchScreen(),
            ),
          ),
          // Favorites route
          GoRoute(
            path: '/favorites',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: FavoritesScreen(),
            ),
          ),
        ],
      ),
      // Article detail route (outside shell)
      GoRoute(
        path: '/article/:id',
        pageBuilder: (context, state) {
          // In real implementation, fetch article by ID or pass as extra
          return const NoTransitionPage(
            child: Scaffold(
              body: Center(child: Text('Детали статьи')),
            ),
          );
        },
      ),
      // Settings route
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) => const NoTransitionPage(
          child: Scaffold(),
        ),
      ),
    ],
  );
}

/// Main navigation shell with bottom bar
class MainNavigationShell extends StatefulWidget {
  final Widget child;

  const MainNavigationShell({Key? key, required this.child}) : super(key: key);

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
          
          switch (index) {
            case 0:
              context.go('/');
              break;
            case 1:
              context.go('/search');
              break;
            case 2:
              context.go('/favorites');
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Лента',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Поиск',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Избранное',
          ),
        ],
      ),
    );
  }
}
