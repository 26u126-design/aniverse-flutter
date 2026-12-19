import 'package:flutter/material.dart';
import '../../core/i18n.dart';
import '../../core/result.dart';
import '../../core/theme.dart';
import '../../data/anilist_repository.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../../widgets/anime_card.dart';

class HomeView extends StatefulWidget {
  final AppStore store;
  const HomeView({super.key, required this.store});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  List<AnimeItem> _trending = [];
  List<AnimeItem> _popular = [];
  String? _bannerNotice;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await Future.wait<ApiResult<List<AnimeItem>>>([
      widget.store.anilist.fetchTrendingAnime(),
      widget.store.anilist.fetchPopularAnime(),
    ]);
    if (!mounted) return;
    final trendRes = results[0];
    final popRes = results[1];

    setState(() {
      _trending = switch (trendRes) {
        ApiSuccess(:final data) => data,
        ApiFailure(:final fallback) => fallback ?? AniListRepository.fallbackAnime,
      };
      _popular = switch (popRes) {
        ApiSuccess(:final data) => data,
        ApiFailure(:final fallback) => fallback ?? AniListRepository.fallbackAnime,
      };
      if (trendRes case ApiFailure(:final message)) {
        _bannerNotice = message;
      }
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final spotlight = _trending.isNotEmpty ? _trending.first : AniListRepository.fallbackAnime.first;
    final inList = store.isInWatchlist(spotlight.malId);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (_bannerNotice != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: MaterialBanner(
              content: Text(_bannerNotice!),
              leading: const Icon(Icons.cloud_off_rounded, color: AppColors.warning),
              actions: [
                TextButton(
                  onPressed: () => setState(() => _bannerNotice = null),
                  child: const Text('Dismiss'),
                ),
              ],
            ),
          ),
        // Hero Spotlight
        Container(
          height: 270,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0x1FFFFFFF)),
            gradient: const LinearGradient(
              colors: [Color(0xFF1F1638), Color(0xFF0E1B2B)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: const LinearGradient(colors: [AppColors.primary, AppColors.pink]),
                ),
                child: const Text('Ad-Free Desktop · AniList Live',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 12),
              Text(spotlight.title, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(spotlight.synopsis, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: () => store.openWatchRoom(spotlight),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Watch In App'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => store.toggleWatchlist(spotlight),
                    icon: Icon(inList ? Icons.check_rounded : Icons.add_rounded),
                    label: Text(inList ? 'In Watchlist' : 'Watchlist'),
                  ),
                  TextButton(
                    onPressed: () => store.setNavIndex(4),
                    child: const Text('Explore All Genres →'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (store.history.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppStrings.t(store.lang, 'continueWatching'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              TextButton(onPressed: store.clearHistory, child: const Text('Clear history')),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 90,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: store.history.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final h = store.history[i];
                return InkWell(
                  onTap: () => store.openWatchRoom(h.anime),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 240,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0x1AFFFFFF)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.play_circle_filled_rounded, color: AppColors.primary, size: 36),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(h.anime.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              const SizedBox(height: 4),
                              Text('Resume · Ep ${h.lastEpisode}',
                                  style: const TextStyle(color: AppColors.cyan, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: kAllGenres
              .take(12)
              .map((g) => ActionChip(label: Text(g), onPressed: () => store.setNavIndex(4)))
              .toList(),
        ),
        const SizedBox(height: 24),
        AnimeGridSection(
          title: AppStrings.t(store.lang, 'openLicense'),
          items: AniListRepository.openLicenseLibrary,
          onTap: store.openWatchRoom,
        ),
        if (_loading)
          const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
        else ...[
          AnimeGridSection(title: AppStrings.t(store.lang, 'trending'), items: _trending, onTap: store.openWatchRoom),
          AnimeGridSection(title: AppStrings.t(store.lang, 'popular'), items: _popular, onTap: store.openWatchRoom),
        ],
      ],
    );
  }
}
