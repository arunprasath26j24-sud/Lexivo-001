import 'package:flutter/material.dart';

import '../services/lexicon_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.service,
  });

  final LexiconService service;

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset lexicon?'),
        content: const Text(
          'This restores the starter vocabulary from assets/data/words.json '
          'and resets today\'s review count.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await service.resetToSeed();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lexicon restored to starter words.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final settings = service.settings;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Appearance',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Theme mode',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_outlined),
                            label: Text('System'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_outlined),
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_outlined),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {settings.themeMode},
                        onSelectionChanged: (selection) {
                          if (selection.isNotEmpty) {
                            service.setThemeMode(selection.first);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Study Goal',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                title: const Text('Daily review target'),
                subtitle: Text(
                  '${settings.dailyGoal} words per day · '
                  '${service.reviewedToday} reviewed today',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Decrease daily goal',
                      onPressed: settings.dailyGoal > 1
                          ? () => service.setDailyGoal(settings.dailyGoal - 1)
                          : null,
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Text(
                      '${settings.dailyGoal}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Increase daily goal',
                      onPressed: settings.dailyGoal < 50
                          ? () => service.setDailyGoal(settings.dailyGoal + 1)
                          : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Data',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                leading: const Icon(Icons.restart_alt),
                title: const Text('Reset starter lexicon'),
                subtitle: Text(
                  'Reload ${LexiconService.seedAssetPath} '
                  '(${service.totalCount} words currently loaded)',
                ),
                onTap: () => _confirmReset(context),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'About',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: const Text('Lexivo'),
                    subtitle: const Text(
                      'Version 1.0.0 · Modular vocabulary trainer',
                    ),
                    onTap: () => showAboutDialog(
                      context: context,
                      applicationName: 'Lexivo',
                      applicationVersion: '1.0.0',
                      applicationIcon: const Icon(
                        Icons.auto_stories,
                        size: 36,
                      ),
                      children: const [
                        Text(
                          'Lexivo helps you collect, organize, and master '
                          'vocabulary with interactive flashcards and clean '
                          'progress tracking.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
