import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/result.dart';
import '../../core/theme.dart';
import '../../data/archive_repository.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';

class ArchiveView extends StatefulWidget {
  final AppStore store;
  const ArchiveView({super.key, required this.store});

  @override
  State<ArchiveView> createState() => _ArchiveViewState();
}

class _ArchiveViewState extends State<ArchiveView> {
  final _searchCtrl = TextEditingController(text: 'classic anime');
  List<AnimeItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _search('classic anime');
  }

  Future<void> _search(String q) async {
    setState(() => _loading = true);
    final res = await widget.store.archive.searchAnimation(q);
    if (!mounted) return;
    setState(() {
      _items = switch (res) {
        ApiSuccess(:final data) => data,
        ApiFailure(:final fallback) => fallback ?? const [],
      };
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text('Free Legal Full-Episode Streams', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        const Text(
          'Official YouTube playlist channels + live Internet Archive MP4 animation.',
          style: TextStyle(color: AppColors.textMuted),
        ),
        const SizedBox(height: 18),
        const Text('Official Free YouTube Anime Channels', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: ArchiveRepository.officialYouTubeChannels
              .map((ch) => ActionChip(
                    avatar: const Icon(Icons.play_circle_fill_rounded, color: AppColors.success, size: 18),
                    label: Text('${ch.name} (${ch.badge})'),
                    onPressed: () => launchUrl(Uri.parse(ch.url), mode: LaunchMode.externalApplication),
                  ))
              .toList(),
        ),
        const SizedBox(height: 24),
        const Text('Internet Archive — Live MP4 Search', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                onSubmitted: _search,
                decoration: const InputDecoration(hintText: 'Search classic anime, animation, sci-fi shorts...'),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(onPressed: () => _search(_searchCtrl.text), child: const Text('Search')),
          ],
        ),
        const SizedBox(height: 16),
        if (_loading)
          const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
        else if (_items.isEmpty)
          const Text('No Internet Archive items loaded. Check your connection.',
              style: TextStyle(color: AppColors.textMuted))
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 260,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
            ),
            itemBuilder: (_, i) {
              final item = _items[i];
              return Card(
                child: InkWell(
                  onTap: () => widget.store.openWatchRoom(item),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Icon(Icons.movie_filter_rounded, color: AppColors.cyan),
                        Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text('Archive MP4 ${item.year}',
                            style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
