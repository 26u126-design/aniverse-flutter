import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/anilist_service.dart';
import '../services/i18n.dart';

class HomeScreen extends StatefulWidget {
  final String langCode;
  final List<HistoryEntry> history;
  final ValueChanged<AnimeItem> onOpenAnime;
  final ValueChanged<AnimeItem> onToggleWatchlist;
  final VoidCallback onClearHistory;
  final List<AnimeItem> watchlist;
  final VoidCallback onJumpBrowse;

  const HomeScreen({
    super.key,
    required this.langCode,
    required this.history,
    required this.onOpenAnime,
    required this.onToggleWatchlist,
    required this.onClearHistory,
    required this.watchlist,
    required this.onJumpBrowse,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<AnimeItem> _trending = [];
  List<AnimeItem> _popular = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      AniListService.fetchTrendingAnime(),
      AniListService.fetchPopularAnime(),
    ]);
    if (!mounted) return;
    setState(() {
      _trending = results[0];
      _popular = results[1];
      _loading = false;
    });
  }

  Widget _buildPosterCard(AnimeItem anime) {
    return InkWell(
      onTap: () => widget.onOpenAnime(anime),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x14FFFFFF)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: anime.imageUrl.isNotEmpty
                  ? Image.network(anime.imageUrl, width: double.infinity, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholderCover(anime))
                  : _placeholderCover(anime),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(anime.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(anime.isOpenLicense ? 'FREE HD' : anime.type,
                          style: const TextStyle(fontSize: 11, color: AppColors.cyan)),
                      if (anime.score != null)
                        Text('★ ${anime.score!.toStringAsFixed(1)}',
                            style: const TextStyle(fontSize: 11, color: Colors.amber)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderCover(AnimeItem anime) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4C1D95), Color(0xFF0F766E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.play_circle_fill_rounded, size: 44, color: Colors.white70),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(anime.title, textAlign: TextAlign.center, maxLines: 2,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<AnimeItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (_, i) => _buildPosterCard(items[i]),
        ),
        const SizedBox(height: 28),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final spotlight = _trending.isNotEmpty ? _trending.first : AniListService.fallbackAnime.first;
    final inList = widget.watchlist.any((a) => a.malId == spotlight.malId);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Container(
          height: 280,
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
              Text(spotlight.title, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(spotlight.synopsis, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: () => widget.onOpenAnime(spotlight),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Watch In App'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => widget.onToggleWatchlist(spotlight),
                    icon: Icon(inList ? Icons.check_rounded : Icons.add_rounded),
                    label: Text(inList ? 'In Watchlist' : 'Watchlist'),
                  ),
                  TextButton(
                    onPressed: widget.onJumpBrowse,
                    child: const Text('Explore All Genres →'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (widget.history.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppStrings.t(widget.langCode, 'continueWatching'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              TextButton(onPressed: widget.onClearHistory, child: const Text('Clear history')),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: widget.history.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final h = widget.history[i];
                return InkWell(
                  onTap: () => widget.onOpenAnime(h.anime),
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
        // Quick Genre Chips
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: kAllGenres
              .take(12)
              .map((g) => ActionChip(
                    label: Text(g),
                    onPressed: widget.onJumpBrowse,
                  ))
              .toList(),
        ),
        const SizedBox(height: 24),
        _section(AppStrings.t(widget.langCode, 'openLicense'), AniListService.openLicenseLibrary),
        if (_loading)
          const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
        else ...[
          _section(AppStrings.t(widget.langCode, 'trending'), _trending),
          _section(AppStrings.t(widget.langCode, 'popular'), _popular),
        ],
      ],
    );
  }
}
