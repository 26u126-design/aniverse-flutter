import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';

class WatchlistScreen extends StatefulWidget {
  final List<AnimeItem> watchlist;
  final ValueChanged<AnimeItem> onOpenAnime;
  final ValueChanged<AnimeItem> onRemove;
  final void Function(AnimeItem anime, String category) onChangeCategory;
  final String Function() onExportJson;

  const WatchlistScreen({
    super.key,
    required this.watchlist,
    required this.onOpenAnime,
    required this.onRemove,
    required this.onChangeCategory,
    required this.onExportJson,
  });

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  String _category = 'all';

  @override
  Widget build(BuildContext context) {
    final filtered = _category == 'all'
        ? widget.watchlist
        : widget.watchlist.where((a) => a.listCategory == _category).toList();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('My Watchlist (${widget.watchlist.length})',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            OutlinedButton.icon(
              onPressed: () {
                final jsonText = widget.onExportJson();
                Clipboard.setData(ClipboardData(text: jsonText));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Watchlist JSON copied to clipboard!')),
                );
              },
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: const Text('Export JSON'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: kWatchlistCategories
              .map((c) => ChoiceChip(
                    label: Text(c['label']!),
                    selected: _category == c['id'],
                    onSelected: (_) => setState(() => _category = c['id']!),
                  ))
              .toList(),
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          const Text('No anime in this category yet. Click "+ Watchlist" on any anime to save it.',
              style: TextStyle(color: AppColors.textMuted))
        else
          ...filtered.map((a) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.bookmark_rounded, color: AppColors.pink),
                  title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${a.type} · ${a.genres.join(', ')}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButton<String>(
                        value: a.listCategory,
                        underline: const SizedBox.shrink(),
                        items: kWatchlistCategories
                            .where((c) => c['id'] != 'all')
                            .map((c) => DropdownMenuItem(value: c['id'], child: Text(c['label']!)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) widget.onChangeCategory(a, v);
                        },
                      ),
                      const SizedBox(width: 8),
                      TextButton(onPressed: () => widget.onOpenAnime(a), child: const Text('Watch')),
                      IconButton(onPressed: () => widget.onRemove(a), icon: const Icon(Icons.delete_outline_rounded)),
                    ],
                  ),
                ),
              )),
      ],
    );
  }
}
