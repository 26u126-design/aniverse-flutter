import 'package:flutter/material.dart';
import '../../data/models.dart';
import '../../state/app_store.dart';

class PluginsView extends StatelessWidget {
  final AppStore store;
  const PluginsView({super.key, required this.store});

  void _showAddPlugin(BuildContext context) {
    final nameCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Custom Source Plugin'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Plugin Name')),
            const SizedBox(height: 10),
            TextField(
              controller: urlCtrl,
              decoration: const InputDecoration(labelText: 'URL Template (use {title})'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.isNotEmpty && urlCtrl.text.isNotEmpty) {
                store.updatePlugins([
                  SourcePlugin(
                    id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
                    name: nameCtrl.text.trim(),
                    type: 'Custom',
                    description: 'User-registered source plugin.',
                    urlTemplate: urlCtrl.text.trim(),
                    languages: const ['en', 'ja'],
                  ),
                  ...store.plugins,
                ]);
              }
              Navigator.pop(context);
            },
            child: const Text('Install'),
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
            const Text('Source Plugins', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
            FilledButton.icon(
              onPressed: () => _showAddPlugin(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Plugin'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...store.plugins.map((p) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: SwitchListTile(
                title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${p.type} — ${p.description}'),
                value: p.enabled,
                onChanged: (val) {
                  final next = store.plugins.map((x) => x.id == p.id ? x.copyWith(enabled: val) : x).toList();
                  store.updatePlugins(next);
                },
              ),
            )),
      ],
    );
  }
}
