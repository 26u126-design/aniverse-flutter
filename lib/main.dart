import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/i18n.dart';
import 'core/theme.dart';
import 'data/storage_repository.dart';
import 'features/archive/archive_view.dart';
import 'features/browse/browse_view.dart';
import 'features/downloads/downloads_view.dart';
import 'features/home/home_view.dart';
import 'features/manga/manga_view.dart';
import 'features/plugins/plugins_view.dart';
import 'features/schedule/schedule_view.dart';
import 'features/watch/watch_view.dart';
import 'features/watchlist/watchlist_view.dart';
import 'state/app_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final store = AppStore(storage: StorageRepository(prefs));
  runApp(AniVerseApp(store: store));
}

class AniVerseApp extends StatelessWidget {
  final AppStore store;
  const AniVerseApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AniVerse — Anime & Manga Desktop App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: DesktopShell(store: store),
    );
  }
}

class DesktopShell extends StatelessWidget {
  final AppStore store;
  const DesktopShell({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 1100;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final pages = [
          HomeView(store: store),
          WatchView(store: store),
          MangaView(store: store),
          ArchiveView(store: store),
          BrowseView(store: store),
          ScheduleView(store: store),
          WatchlistView(store: store),
          DownloadsView(store: store),
          PluginsView(store: store),
        ];

        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                backgroundColor: AppColors.surface,
                extended: wide,
                selectedIndex: store.navIndex,
                onDestinationSelected: store.setNavIndex,
                leading: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: const LinearGradient(colors: [AppColors.primary, AppColors.pink]),
                        ),
                        child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
                      ),
                      if (wide) ...[
                        const SizedBox(width: 10),
                        const Text('AniVerse', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
                      ],
                    ],
                  ),
                ),
                destinations: [
                  NavigationRailDestination(
                      icon: const Icon(Icons.home_rounded), label: Text(AppStrings.t(store.lang, 'home'))),
                  NavigationRailDestination(
                      icon: const Icon(Icons.live_tv_rounded), label: Text(AppStrings.t(store.lang, 'watch'))),
                  NavigationRailDestination(
                      icon: const Icon(Icons.menu_book_rounded), label: Text(AppStrings.t(store.lang, 'manga'))),
                  NavigationRailDestination(
                      icon: const Icon(Icons.video_library_rounded), label: Text(AppStrings.t(store.lang, 'archive'))),
                  NavigationRailDestination(
                      icon: const Icon(Icons.grid_view_rounded), label: Text(AppStrings.t(store.lang, 'browse'))),
                  NavigationRailDestination(
                      icon: const Icon(Icons.calendar_today_rounded), label: Text(AppStrings.t(store.lang, 'schedule'))),
                  NavigationRailDestination(
                      icon: const Icon(Icons.bookmark_rounded), label: Text(AppStrings.t(store.lang, 'watchlist'))),
                  NavigationRailDestination(
                      icon: const Icon(Icons.download_rounded), label: Text(AppStrings.t(store.lang, 'downloads'))),
                  NavigationRailDestination(
                      icon: const Icon(Icons.extension_rounded), label: Text(AppStrings.t(store.lang, 'plugins'))),
                ],
              ),
              const VerticalDivider(width: 1, thickness: 1, color: Color(0x14FFFFFF)),
              Expanded(child: pages[store.navIndex]),
            ],
          ),
        );
      },
    );
  }
}
