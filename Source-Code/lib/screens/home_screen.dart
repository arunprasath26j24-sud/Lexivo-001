import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../theme/lexivo_theme.dart';
import '../widgets/responsive_layout.dart';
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
    final semantics = context.lexivoColors;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final featured = service.wordOfTheDay;
        final recentWords = service.words.take(4).toList(growable: false);

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= LexivoBreakpoints.medium;
            final padding =
                isWide ? LexivoSpacing.pageWide : LexivoSpacing.pageCompact;

            return ResponsiveContent(
              child: ListView(
                padding: padding,
                children: [
                  if (featured != null) ...[
                    _HeroWordCard(
                      word: featured,
                      onTap: () => _openWordDetail(context, featured.id),
                      onToggleSaved: () => service.toggleSaved(featured.id),
                    ),
                    const SizedBox(height: LexivoSpacing.md),
                  ],
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(LexivoSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.track_changes,
                                      size: 18,
                                      color: scheme.primary,
                                    ),
                                    const SizedBox(width: LexivoSpacing.xs),
                                    Flexible(
                                      child: Text(
                                        'Daily goal',
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: LexivoSpacing.xs),
                              Text(
                                '${service.reviewedToday}/${service.settings.dailyGoal} reviewed',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.primary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: LexivoSpacing.sm),
                          ClipRRect(
                            borderRadius: LexivoRadii.pillAll,
                            child: LinearProgressIndicator(
                              value: service.dailyProgress,
                              minHeight: 8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: LexivoSpacing.md),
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
                      const SizedBox(width: LexivoSpacing.sm),
                      Expanded(
                        child: StatCard(
                          label: 'Saved',
                          value: '${service.savedCount}',
                          icon: Icons.bookmark_outline,
                          accentColor: semantics.warning,
                          onTap: () => onOpenLibrary(LibraryFilter.saved),
                        ),
                      ),
                      const SizedBox(width: LexivoSpacing.sm),
                      Expanded(
                        child: StatCard(
                          label: 'Mastered',
                          value: '${service.masteredCount}',
                          icon: Icons.check_circle_outline,
                          accentColor: semantics.success,
                          onTap: () => onOpenLibrary(LibraryFilter.mastered),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: LexivoSpacing.md),
                  Wrap(
                    spacing: LexivoSpacing.sm,
                    runSpacing: LexivoSpacing.xs,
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
                  const SizedBox(height: LexivoSpacing.xl),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Recent vocabulary',
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: LexivoSpacing.xs),
                      TextButton.icon(
                        onPressed: () => onOpenLibrary(LibraryFilter.all),
                        label: const Text('View all'),
                        icon: const Icon(Icons.chevron_right, size: 18),
                        iconAlignment: IconAlignment.end,
                      ),
                    ],
                  ),
                  const SizedBox(height: LexivoSpacing.xs),
                  if (recentWords.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(LexivoSpacing.lg),
                        child: Column(
                          children: [
                            const Text('Your lexicon is empty.'),
                            const SizedBox(height: LexivoSpacing.xs),
                            TextButton.icon(
                              onPressed: onAddWord,
                              icon: const Icon(Icons.add),
                              label: const Text('Add your first word'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (isWide)
                    _buildTwoColumnGrid(context, recentWords)
                  else
                    Column(
                      children: [
                        for (final word in recentWords) ...[
                          WordCard(
                            word: word,
                            onTap: () => _openWordDetail(context, word.id),
                            onToggleSaved: () => service.toggleSaved(word.id),
                            onToggleMastered: () =>
                                service.toggleMastered(word.id),
                          ),
                          const SizedBox(height: LexivoSpacing.xs),
                        ],
                      ],
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTwoColumnGrid(BuildContext context, List<WordEntry> words) {
    final rows = <Widget>[];
    for (var i = 0; i < words.length; i += 2) {
      final left = words[i];
      final right = i + 1 < words.length ? words[i + 1] : null;
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: WordCard(
                word: left,
                onTap: () => _openWordDetail(context, left.id),
                onToggleSaved: () => service.toggleSaved(left.id),
                onToggleMastered: () => service.toggleMastered(left.id),
              ),
            ),
            const SizedBox(width: LexivoSpacing.sm),
            Expanded(
              child: right == null
                  ? const SizedBox.shrink()
                  : WordCard(
                      word: right,
                      onTap: () => _openWordDetail(context, right.id),
                      onToggleSaved: () => service.toggleSaved(right.id),
                      onToggleMastered: () => service.toggleMastered(right.id),
                    ),
            ),
          ],
        ),
      );
      if (i + 2 < words.length) {
        rows.add(const SizedBox(height: LexivoSpacing.sm));
      }
    }
    return Column(children: rows);
  }
}

class _HeroWordCard extends StatelessWidget {
  const _HeroWordCard({
    required this.word,
    required this.onTap,
    required this.onToggleSaved,
  });

  final WordEntry word;
  final VoidCallback onTap;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onPrimary;

    return Container(
      decoration: BoxDecoration(
        borderRadius: LexivoRadii.xlAll,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary,
            Color.lerp(scheme.primary, scheme.tertiary, 0.35) ?? scheme.primary,
          ],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(LexivoSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: LexivoSpacing.sm,
                        vertical: LexivoSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: foreground.withValues(alpha: 0.16),
                        borderRadius: LexivoRadii.pillAll,
                      ),
                      child: Text(
                        'WORD OF THE DAY',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: foreground,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip:
                          word.isSaved ? 'Remove bookmark' : 'Bookmark word',
                      onPressed: onToggleSaved,
                      icon: Icon(
                        word.isSaved ? Icons.bookmark : Icons.bookmark_border,
                        color: foreground,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LexivoSpacing.sm),
                Text(
                  word.term,
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: foreground,
                  ),
                ),
                if (word.phonetic.isNotEmpty) ...[
                  const SizedBox(height: LexivoSpacing.xxs),
                  Text(
                    '${word.phonetic} · ${word.partOfSpeech}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: foreground.withValues(alpha: 0.88),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                const SizedBox(height: LexivoSpacing.sm),
                Text(
                  word.definition,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: foreground.withValues(alpha: 0.95),
                  ),
                ),
                const SizedBox(height: LexivoSpacing.lg),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: foreground,
                    foregroundColor: scheme.primary,
                    elevation: 0,
                  ),
                  onPressed: onTap,
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: const Text('Explore word'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
