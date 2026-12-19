import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';

class DownloadsView extends StatelessWidget {
  final AppStore store;
  const DownloadsView({super.key, required this.store});

  void _showAddDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Direct Media URL'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
            const SizedBox(height: 10),
            TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'Direct MP4/WebM URL')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (titleCtrl.text.isNotEmpty && urlCtrl.text.isNotEmpty) {
                store.addDownload(DownloadItem(
                  id: 'dl-${DateTime.now().millisecondsSinceEpoch}',
                  title: titleCtrl.text.trim(),
                  url: urlCtrl.text.trim(),
                  language: 'English',
                  quality: 'Direct URL',
                ));
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Downloads & Offline Queue', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            FilledButton.icon(
              onPressed: () => _showAddDialog(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Direct URL'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (store.downloads.isEmpty)
          const Text('No saved bookmarks or direct downloads yet.', style: TextStyle(color: AppColors.textMuted))
        else
          ...store.downloads.map((d) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: const Icon(Icons.download_done_rounded, color: AppColors.success),
                  title: Text(d.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${d.status} · ${d.language} · ${d.quality}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () => launchUrl(Uri.parse(d.url), mode: LaunchMode.externalApplication),
                        child: const Text('Open'),
                      ),
                      IconButton(
                        onPressed: () => store.removeDownload(d.id),
                        icon: const Icon(Icons.delete_outline_rounded),
                      ),
                    ],
                  ),
                ),
              )),
      ],
    );
  }
}
