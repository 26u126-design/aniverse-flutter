import 'package:flutter/material.dart';
import '../../core/result.dart';
import '../../core/theme.dart';
import '../../data/anilist_repository.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';
import '../../widgets/anime_card.dart';
import 'manga_reader_view.dart';

class MangaView extends StatefulWidget {
  final AppStore store;
  const MangaView({super.key, required this.store});

  @override
  State<MangaView> createState() => _MangaViewState();
}

class _MangaViewState extends State<MangaView> {
  final _searchCtrl = TextEditingController();
  List<MangaItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch([String q = '']) async {
    setState(() => _loading = true);
    final res = await widget.store.anilist.fetchManga(search: q);
    if (!mounted) return;
    setState(() {
      _items = switch (res) {
        ApiSuccess(:final data) => data,
        ApiFailure(:final fallback) => fallback ?? AniListRepository.fallbackManga,
      };
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text('Manga Hub & Ad-Free Reader', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text(
          'Live AniList manga discovery with official free links and a vertical/page ad-free reader.',
          style: TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                onSubmitted: _fetch,
                decoration: const InputDecoration(
                  hintText: 'Search manga (Berserk, One Piece, Vagabond, Frieren...)',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton(onPressed: () => _fetch(_searchCtrl.text), child: const Text('Search')),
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
              final m = _items[i];
              return MediaPosterCard(
                title: m.title,
                imageUrl: m.imageUrl,
                badge: m.chapters != null ? '${m.chapters} ch' : 'Ongoing',
                score: m.score,
                fallbackIcon: Icons.menu_book_rounded,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => MangaReaderView(manga: m)),
                ),
              );
            },
          ),
      ],
    );
  }
}
