import 'package:flutter/material.dart';
import '../../core/result.dart';
import '../../data/anilist_repository.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../../widgets/anime_card.dart';

class BrowseView extends StatefulWidget {
  final AppStore store;
  const BrowseView({super.key, required this.store});

  @override
  State<BrowseView> createState() => _BrowseViewState();
}

class _BrowseViewState extends State<BrowseView> {
  final _searchCtrl = TextEditingController();
  String? _selectedGenre;
  String? _selectedFormat;
  String _sort = 'POPULARITY_DESC';
  List<AnimeItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await widget.store.anilist.searchAnime(
      query: _searchCtrl.text,
      genre: _selectedGenre,
      format: _selectedFormat,
      sort: _sort,
    );
    if (!mounted) return;
    setState(() {
      _items = switch (res) {
        ApiSuccess(:final data) => data,
        ApiFailure(:final fallback) => fallback ?? AniListRepository.fallbackAnime,
      };
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text('All Anime & Genres', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 260,
              child: TextField(
                controller: _searchCtrl,
                onSubmitted: (_) => _load(),
                decoration: const InputDecoration(hintText: 'Search anime...', prefixIcon: Icon(Icons.search)),
              ),
            ),
            DropdownButton<String?>(
              value: _selectedGenre,
              hint: const Text('Genre'),
              items: [
                const DropdownMenuItem(value: null, child: Text('All Genres')),
                ...kAllGenres.map((g) => DropdownMenuItem(value: g, child: Text(g))),
              ],
              onChanged: (v) {
                setState(() => _selectedGenre = v);
                _load();
              },
            ),
            DropdownButton<String?>(
              value: _selectedFormat,
              hint: const Text('Format'),
              items: const [
                DropdownMenuItem(value: null, child: Text('All Formats')),
                DropdownMenuItem(value: 'TV', child: Text('TV')),
                DropdownMenuItem(value: 'MOVIE', child: Text('Movie')),
                DropdownMenuItem(value: 'OVA', child: Text('OVA')),
                DropdownMenuItem(value: 'ONA', child: Text('ONA')),
              ],
              onChanged: (v) {
                setState(() => _selectedFormat = v);
                _load();
              },
            ),
            DropdownButton<String>(
              value: _sort,
              items: const [
                DropdownMenuItem(value: 'POPULARITY_DESC', child: Text('Popularity')),
                DropdownMenuItem(value: 'SCORE_DESC', child: Text('Highest Rated')),
                DropdownMenuItem(value: 'TRENDING_DESC', child: Text('Trending')),
              ],
              onChanged: (v) {
                if (v != null) {
                  setState(() => _sort = v);
                  _load();
                }
              },
            ),
            FilledButton(onPressed: _load, child: const Text('Apply')),
          ],
        ),
        const SizedBox(height: 20),
        if (_loading)
          const Center(child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator()))
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.68,
            ),
            itemBuilder: (_, i) {
              final a = _items[i];
              return MediaPosterCard(
                title: a.title,
                imageUrl: a.imageUrl,
                badge: a.type,
                score: a.score,
                onTap: () => widget.store.openWatchRoom(a),
              );
            },
          ),
      ],
    );
  }
}
