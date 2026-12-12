import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/models.dart';
import 'services/i18n.dart';
import 'services/storage_service.dart';
import 'screens/home_screen.dart';
import 'screens/watch_room_screen.dart';
import 'screens/manga_screen.dart';
import 'screens/archive_screen.dart';
import 'screens/browse_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/watchlist_screen.dart';
import 'screens/downloads_screen.dart';
import 'screens/plugins_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final storage = StorageService(prefs);
  runApp(AniVerseApp(storage: storage));
}

class AniVerseApp extends StatelessWidget {
  final StorageService storage;
  const AniVerseApp({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AniVerse — Anime & Manga Desktop App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.pink,
          tertiary: AppColors.cyan,
          surface: AppColors.surface,
        ),
        cardTheme: CardThemeData(
          color: AppColors.card,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      home: DesktopShell(storage: storage),
    );
  }
}

class DesktopShell extends StatefulWidget {
  final StorageService storage;
  const DesktopShell({super.key, required this.storage});

  @override
  State<DesktopShell> createState() => _DesktopShellState();
}

class _DesktopShellState extends State<DesktopShell> {
  int _selectedIndex = 0;
  AnimeItem? _activeAnime;
  late String _lang;
  late String _subDub;
  late List<AnimeItem> _watchlist;
  late List<HistoryEntry> _history;
  late List<DownloadItem> _downloads;
  late List<SourcePlugin> _plugins;

  @override
  void initState() {
    super.initState();
    _lang = widget.storage.language;
    _subDub = widget.storage.subDub;
    _watchlist = widget.storage.getWatchlist();
    _history = widget.storage.getHistory();
    _downloads = widget.storage.getDownloads();
    _plugins = widget.storage.getPlugins();
  }

  void _openAnime(AnimeItem anime) {
    setState(() {
      _activeAnime = anime;
      _selectedIndex = 1;
    });
  }

  void _toggleWatchlist(AnimeItem anime) {
    setState(() {
      final exists = _watchlist.any((a) => a.malId == anime.malId);
      if (exists) {
        _watchlist.removeWhere((a) => a.malId == anime.malId);
      } else {
        _watchlist.insert(0, anime);
      }
    });
    widget.storage.saveWatchlist(_watchlist);
  }

  void _changeCategory(AnimeItem anime, String category) {
    setState(() {
      _watchlist = _watchlist
          .map((a) => a.malId == anime.malId ? a.copyWith(listCategory: category) : a)
          .toList();
    });
    widget.storage.saveWatchlist(_watchlist);
  }

  Future<void> _recordHistory(AnimeItem anime, int episode) async {
    final next = await widget.storage.recordHistory(anime, episode);
    if (mounted) setState(() => _history = next);
  }

  void _addDownload(DownloadItem item) {
    setState(() => _downloads.insert(0, item));
    widget.storage.saveDownloads(_downloads);
  }

  void _removeDownload(String id) {
    setState(() => _downloads.removeWhere((d) => d.id == id));
    widget.storage.saveDownloads(_downloads);
  }

  void _updatePlugins(List<SourcePlugin> next) {
    setState(() => _plugins = next);
    widget.storage.savePlugins(next);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 1100;
    final pages = [
      HomeScreen(
        langCode: _lang,
        history: _history,
        onOpenAnime: _openAnime,
        onToggleWatchlist: _toggleWatchlist,
        onClearHistory: () async {
          await widget.storage.clearHistory();
          if (mounted) setState(() => _history = []);
        },
        watchlist: _watchlist,
        onJumpBrowse: () => setState(() => _selectedIndex = 4),
      ),
      WatchRoomScreen(
        anime: _activeAnime,
        storage: widget.storage,
        plugins: _plugins,
        langCode: _lang,
        subDub: _subDub,
        isInWatchlist: _activeAnime != null && _watchlist.any((a) => a.malId == _activeAnime!.malId),
        onToggleWatchlist: _toggleWatchlist,
        onAddDownload: _addDownload,
        onChangeLang: (code) {
          setState(() => _lang = code);
          widget.storage.setLanguage(code);
        },
        onChangeSubDub: (mode) {
          setState(() => _subDub = mode);
          widget.storage.setSubDub(mode);
        },
        onRecordHistory: _recordHistory,
      ),
      const MangaScreen(),
      ArchiveScreen(onOpenAnime: _openAnime),
      BrowseScreen(onOpenAnime: _openAnime),
      ScheduleScreen(onOpenAnime: _openAnime),
      WatchlistScreen(
        watchlist: _watchlist,
        onOpenAnime: _openAnime,
        onRemove: _toggleWatchlist,
        onChangeCategory: _changeCategory,
        onExportJson: () => widget.storage.exportWatchlistJson(_watchlist),
      ),
      DownloadsScreen(
        downloads: _downloads,
        onAdd: _addDownload,
        onRemove: _removeDownload,
      ),
      PluginsScreen(
        plugins: _plugins,
        onChanged: _updatePlugins,
      ),
    ];

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            backgroundColor: AppColors.surface,
            extended: wide,
            selectedIndex: _selectedIndex,
            onDestinationSelected: (i) => setState(() => _selectedIndex = i),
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
              NavigationRailDestination(icon: const Icon(Icons.home_rounded), label: Text(AppStrings.t(_lang, 'home'))),
              NavigationRailDestination(icon: const Icon(Icons.live_tv_rounded), label: Text(AppStrings.t(_lang, 'watch'))),
              NavigationRailDestination(icon: const Icon(Icons.menu_book_rounded), label: Text(AppStrings.t(_lang, 'manga'))),
              NavigationRailDestination(icon: const Icon(Icons.video_library_rounded), label: Text(AppStrings.t(_lang, 'archive'))),
              NavigationRailDestination(icon: const Icon(Icons.grid_view_rounded), label: Text(AppStrings.t(_lang, 'browse'))),
              NavigationRailDestination(icon: const Icon(Icons.calendar_today_rounded), label: Text(AppStrings.t(_lang, 'schedule'))),
              NavigationRailDestination(icon: const Icon(Icons.bookmark_rounded), label: Text(AppStrings.t(_lang, 'watchlist'))),
              NavigationRailDestination(icon: const Icon(Icons.download_rounded), label: Text(AppStrings.t(_lang, 'downloads'))),
              NavigationRailDestination(icon: const Icon(Icons.extension_rounded), label: Text(AppStrings.t(_lang, 'plugins'))),
            ],
          ),
          const VerticalDivider(width: 1, thickness: 1, color: Color(0x14FFFFFF)),
          Expanded(child: pages[_selectedIndex]),
        ],
      ),
    );
  }
}
