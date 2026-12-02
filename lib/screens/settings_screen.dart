import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/game_config.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Sons'),
            subtitle: const Text('Semis, captures et fin de partie'),
            value: settings.soundEnabled,
            onChanged: settings.setSoundEnabled,
          ),
          const Divider(height: 32),
          Text("Niveau de l'IA",
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          SegmentedButton<AiLevel>(
            segments: [
              for (final l in AiLevel.values)
                ButtonSegment(value: l, label: Text(l.label)),
            ],
            selected: {settings.aiLevel},
            onSelectionChanged: (s) => settings.setAiLevel(s.first),
          ),
          const SizedBox(height: 12),
          const Text(
            'Facile : joue au hasard.\n'
            'Moyen : anticipe 2 coups.\n'
            'Difficile : anticipe 6 coups.',
          ),
        ],
      ),
    );
  }
}