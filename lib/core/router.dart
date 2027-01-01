import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/home/home_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/quran/quran_screen.dart';
import '../features/quran/reader_screen.dart';
import 'localization/strings.dart';

final routerProvider = Provider<GoRouter>((ref) => GoRouter(routes: [
      GoRoute(
        path: '/surah/:id',
        builder: (_, state) => ReaderScreen(
          surah: int.parse(state.pathParameters['id']!),
          ayah: int.parse(state.uri.queryParameters['ayah'] ?? '1'),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            _Shell(path: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
          GoRoute(path: '/quran', builder: (_, __) => const QuranScreen()),
          GoRoute(path: '/qibla', builder: (_, __) => const _Later('qibla')),
          GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
        ],
      ),
    ]));

class _Shell extends StatelessWidget {
  const _Shell({required this.path, required this.child});
  final String path;
  final Widget child;
  static const tabs = [
    ('/', 'home', Icons.home_outlined),
    ('/quran', 'quran', Icons.menu_book_outlined),
    ('/qibla', 'qibla', Icons.explore_outlined),
    ('/settings', 'settings', Icons.settings_outlined),
  ];
  @override
  Widget build(BuildContext context) {
    final i = tabs.indexWhere((t) => t.$1 == path);
    return Scaffold(
      body: SafeArea(child: child),
      bottomNavigationBar: NavigationBar(
        selectedIndex: i < 0 ? 0 : i,
        onDestinationSelected: (n) => context.go(tabs[n].$1),
        destinations: [
          for (final t in tabs)
            NavigationDestination(icon: Icon(t.$3), label: context.tr(t.$2)),
        ],
      ),
    );
  }
}

class _Later extends StatelessWidget {
  const _Later(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Center(
        child: Text('${context.tr(title)}\n${context.tr('later')}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge),
      );
}
