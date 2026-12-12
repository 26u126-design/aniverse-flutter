import 'package:flutter/material.dart';
import '../models/models.dart';

class PluginsScreen extends StatelessWidget {
  final List<SourcePlugin> plugins;
  final ValueChanged<List<SourcePlugin>> onChanged;

  const PluginsScreen({super.key, required this.plugins, required this.onChanged});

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
                onChanged([
                  SourcePlugin(
                    id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
                    name: nameCtrl.text.trim(),
                    type: 'Custom',
                    description: 'User-registered source plugin.',
                    urlTemplate: urlCtrl.text.trim(),
                    languages: const ['en', 'ja'],
                  ),
                  ...plugins,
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
        ...plugins.map((p) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: SwitchListTile(
                title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${p.type} — ${p.description}'),
                value: p.enabled,
                onChanged: (val) {
                  final next = plugins.map((x) => x.id == p.id ? x.copyWith(enabled: val) : x).toList();
                  onChanged(next);
                },
              ),
            )),
      ],
    );
  }
}
