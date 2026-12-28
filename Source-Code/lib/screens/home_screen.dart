import 'package:flutter/material.dart';

import '../services/lexicon_service.dart';
import '../widgets/stat_card.dart';
import '../widgets/word_card.dart';
import 'word_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.service,
    required this.onOpenLibrary,
    required this.onOpenPractice,
    required this.onAddWord,
  });

  final LexiconService service;
  final void Function(LibraryFilter filter) onOpenLibrary;
  final VoidCallback onOpenPractice;
  final VoidCallback onAddWord;

  void _openWordDetail(BuildContext context, String wordId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordDetailScreen(service: service, wordId: wordId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final featured = service.wordOfTheDay;
        final recentWords = service.words.take(4).toList(growable: false);

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Card(
              color: scheme.surfaceContainerHigh,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Daily goal',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${service.reviewedToday} / ${service.settings.dailyGoal} reviewed',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: service.dailyProgress,
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (featured != null) ...[
              Card(
                color: scheme.primaryContainer,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _openWordDetail(context, featured.id),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'WORD OF THE DAY',
                              style: theme.textTheme.labelSmall?.copyWith(
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w700,
                                color: scheme.onPrimaryContainer
                                    .withValues(alpha: 0.8),
                              ),
                            ),
                            IconButton(
                              tooltip: featured.isSaved
                                  ? 'Remove bookmark'
                                  : 'Bookmark word',
                              onPressed: () => service.toggleSaved(featured.id),
                              icon: Icon(
                                featured.isSaved
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          featured.term,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        if (featured.phonetic.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            '${featured.phonetic} · ${featured.partOfSpeech}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onPrimaryContainer
                                  .withValues(alpha: 0.8),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Text(
                          featured.definition,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: 14),
                        FilledButton.tonalIcon(
                          onPressed: () => _openWordDetail(context, featured.id),
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('Explore word'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Total words',
                    value: '${service.totalCount}',
                    icon: Icons.library_books_outlined,
                    onTap: () => onOpenLibrary(LibraryFilter.all),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    label: 'Saved',
                    value: '${service.savedCount}',
                    icon: Icons.bookmark_outline,
                    accentColor: scheme.tertiary,
                    onTap: () => onOpenLibrary(LibraryFilter.saved),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: StatCard(
                    label: 'Mastered',
                    value: '${service.masteredCount}',
                    icon: Icons.check_circle_outline,
                    accentColor: scheme.secondary,
                    onTap: () => onOpenLibrary(LibraryFilter.mastered),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: onOpenPractice,
                  icon: const Icon(Icons.style_outlined),
                  label: const Text('Practice Flashcards'),
                ),
                OutlinedButton.icon(
                  onPressed: onAddWord,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Word'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent vocabulary',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: () => onOpenLibrary(LibraryFilter.all),
                  child: const Text('View all'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (recentWords.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text('Your lexicon is empty.'),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: onAddWord,
                        icon: const Icon(Icons.add),
                        label: const Text('Add your first word'),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...recentWords.map(
                (word) => WordCard(
                  word: word,
                  onTap: () => _openWordDetail(context, word.id),
                  onToggleSaved: () => service.toggleSaved(word.id),
                  onToggleMastered: () => service.toggleMastered(word.id),
                ),
              ),
          ],
        );
      },
    );
  }
}
