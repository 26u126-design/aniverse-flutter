import 'package:flutter/foundation.dart';
import '../data/anilist_repository.dart';
import '../data/aniskip_repository.dart';
import '../data/archive_repository.dart';
import '../data/models.dart';
import '../data/storage_repository.dart';

/// Centralized reactive store for AniVerse Desktop (unidirectional state flow).
class AppStore extends ChangeNotifier {
  final StorageRepository storage;
  final AniListRepository anilist;
  final AniSkipRepository aniskip;
  final ArchiveRepository archive;

  AppStore({
    required this.storage,
    AniListRepository? anilist,
    AniSkipRepository? aniskip,
    ArchiveRepository? archive,
  })  : anilist = anilist ?? AniListRepository(),
        aniskip = aniskip ?? AniSkipRepository(),
        archive = archive ?? ArchiveRepository() {
    _lang = storage.language;
    _subDub = storage.subDub;
    _watchlist = storage.getWatchlist();
    _history = storage.getHistory();
    _downloads = storage.getDownloads();
    _plugins = storage.getPlugins();
  }

  int _navIndex = 0;
  int get navIndex => _navIndex;

  AnimeItem? _activeAnime;
  AnimeItem? get activeAnime => _activeAnime;

  late String _lang;
  String get lang => _lang;

  late String _subDub;
  String get subDub => _subDub;

  late List<AnimeItem> _watchlist;
  List<AnimeItem> get watchlist => List.unmodifiable(_watchlist);

  late List<HistoryEntry> _history;
  List<HistoryEntry> get history => List.unmodifiable(_history);

  late List<DownloadItem> _downloads;
  List<DownloadItem> get downloads => List.unmodifiable(_downloads);

  late List<SourcePlugin> _plugins;
  List<SourcePlugin> get plugins => List.unmodifiable(_plugins);

  void setNavIndex(int index) {
    _navIndex = index;
    notifyListeners();
  }

  void openWatchRoom(AnimeItem anime) {
    _activeAnime = anime;
    _navIndex = 1;
    notifyListeners();
  }

  void setLanguage(String code) {
    _lang = code;
    storage.setLanguage(code);
    notifyListeners();
  }

  void setSubDub(String mode) {
    _subDub = mode;
    storage.setSubDub(mode);
    notifyListeners();
  }

  bool isInWatchlist(int malId) => _watchlist.any((a) => a.malId == malId);

  void toggleWatchlist(AnimeItem anime) {
    if (isInWatchlist(anime.malId)) {
      _watchlist = _watchlist.where((a) => a.malId != anime.malId).toList();
    } else {
      _watchlist = [anime, ..._watchlist];
    }
    storage.saveWatchlist(_watchlist);
    notifyListeners();
  }

  void updateWatchlistCategory(AnimeItem anime, String category) {
    _watchlist = _watchlist
        .map((a) => a.malId == anime.malId ? a.copyWith(listCategory: category) : a)
        .toList();
    storage.saveWatchlist(_watchlist);
    notifyListeners();
  }

  Future<void> recordHistory(AnimeItem anime, int episode) async {
    _history = await storage.recordHistory(anime, episode);
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await storage.clearHistory();
    _history = [];
    notifyListeners();
  }

  void addDownload(DownloadItem item) {
    _downloads = [item, ..._downloads];
    storage.saveDownloads(_downloads);
    notifyListeners();
  }

  void removeDownload(String id) {
    _downloads = _downloads.where((d) => d.id != id).toList();
    storage.saveDownloads(_downloads);
    notifyListeners();
  }

  void updatePlugins(List<SourcePlugin> next) {
    _plugins = next;
    storage.savePlugins(next);
    notifyListeners();
  }
}
