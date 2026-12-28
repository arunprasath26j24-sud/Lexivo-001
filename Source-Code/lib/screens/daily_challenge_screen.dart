import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../theme/lexivo_theme.dart';
import '../widgets/responsive_layout.dart';
import 'quiz_screen.dart';
import 'word_detail_screen.dart';

/// Daily vocabulary challenge featuring new words, beginner-friendly
/// examples, and a live completion indicator.
class DailyChallengeScreen extends StatelessWidget {
  const DailyChallengeScreen({
    super.key,
    required this.service,
  });

  final LexiconService service;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.lexivoColors;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final challengeWords = service.dailyChallengeWords;
        final completedCount = service.dailyChallengeCompletedCount;
        final totalCount = service.dailyChallengeTotalCount;
        final progress = service.dailyChallengeProgress;
        final isComplete = service.isDailyChallengeComplete;
        final percent = (progress * 100).round();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Daily Challenge'),
            actions: [
              if (challengeWords.isNotEmpty)
                IconButton(
                  tooltip: 'New challenge set',
                  onPressed: () => service.resetDailyChallenge(nextSet: true),
                  icon: const Icon(Icons.refresh),
                ),
            ],
          ),
          body: ResponsiveContent(
            maxWidth: LexivoBreakpoints.maxReadingWidth,
            child: challengeWords.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(LexivoSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.emoji_events_outlined,
                            size: 56,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: LexivoSpacing.sm),
                          Text(
                            'Add vocabulary words to unlock your daily challenge.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(LexivoSpacing.md),
                    children: [
                      // Completion Indicator Header Card
                      Container(
                        padding: const EdgeInsets.all(LexivoSpacing.lg),
                        decoration: BoxDecoration(
                          borderRadius: LexivoRadii.xlAll,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isComplete
                                ? [
                                    semantics.successContainer,
                                    Color.lerp(
                                      semantics.successContainer,
                                      scheme.surface,
                                      0.25,
                                    )!,
                                  ]
                                : [
                                    scheme.primaryContainer,
                                    Color.lerp(
                                      scheme.primaryContainer,
                                      scheme.secondaryContainer,
                                      0.45,
                                    )!,
                                  ],
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isComplete
                                            ? 'CHALLENGE COMPLETE'
                                            : 'TODAY\'S CHALLENGE',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: isComplete
                                              ? semantics.onSuccessContainer
                                              : scheme.onPrimaryContainer,
                                          letterSpacing: 1.0,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        isComplete
                                            ? 'All $totalCount words completed!'
                                            : 'Learn $totalCount new words today',
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(
                                          color: isComplete
                                              ? semantics.onSuccessContainer
                                              : scheme.onPrimaryContainer,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: LexivoSpacing.sm),
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    SizedBox(
                                      width: 56,
                                      height: 56,
                                      child: CircularProgressIndicator(
                                        value: progress,
                                        strokeWidth: 6,
                                        backgroundColor: (isComplete
                                                ? semantics.onSuccessContainer
                                                : scheme.onPrimaryContainer)
                                            .withValues(alpha: 0.16),
                                        color: isComplete
                                            ? semantics.success
                                            : scheme.primary,
                                      ),
                                    ),
                                    Text(
                                      '$percent%',
                                      style:
                                          theme.textTheme.labelLarge?.copyWith(
                                        color: isComplete
                                            ? semantics.onSuccessContainer
                                            : scheme.onPrimaryContainer,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: LexivoSpacing.md),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '$completedCount of $totalCount completed',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: isComplete
                                        ? semantics.onSuccessContainer
                                        : scheme.onPrimaryContainer,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(totalCount, (index) {
                                    final done = service
                                        .isDailyChallengeWordCompleted(
                                      challengeWords[index].id,
                                    );
                                    return Container(
                                      width: 12,
                                      height: 12,
                                      margin: EdgeInsets.only(
                                        left: index == 0 ? 0 : 6,
                                      ),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: done
                                            ? (isComplete
                                                ? semantics.success
                                                : scheme.primary)
                                            : (isComplete
                                                    ? semantics
                                                        .onSuccessContainer
                                                    : scheme.onPrimaryContainer)
                                                .withValues(alpha: 0.2),
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                            const SizedBox(height: LexivoSpacing.xs),
                            ClipRRect(
                              borderRadius: LexivoRadii.pillAll,
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 8,
                                color: isComplete
                                    ? semantics.success
                                    : scheme.primary,
                              ),
                            ),
                            if (isComplete) ...[
                              const SizedBox(height: LexivoSpacing.md),
                              Wrap(
                                spacing: LexivoSpacing.sm,
                                runSpacing: LexivoSpacing.xs,
                                children: [
                                  FilledButton.icon(
                                    onPressed: () =>
                                        service.resetDailyChallenge(
                                      nextSet: true,
                                    ),
                                    icon: const Icon(Icons.auto_awesome),
                                    label: const Text('New Challenge Set'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () =>
                                        Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            QuizScreen(service: service),
                                      ),
                                    ),
                                    icon: const Icon(Icons.quiz_outlined),
                                    label: const Text('Test Yourself'),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: LexivoSpacing.lg),

                      // Challenge Word Cards
                      for (var i = 0; i < challengeWords.length; i++) ...[
                        _ChallengeWordCard(
                          index: i + 1,
                          word: challengeWords[i],
                          isCompleted: service.isDailyChallengeWordCompleted(
                            challengeWords[i].id,
                          ),
                          onComplete: () => service
                              .completeDailyChallengeWord(challengeWords[i].id),
                          onToggleSaved: () =>
                              service.toggleSaved(challengeWords[i].id),
                          onOpenDetails: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => WordDetailScreen(
                                service: service,
                                wordId: challengeWords[i].id,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: LexivoSpacing.md),
                      ],
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _ChallengeWordCard extends StatelessWidget {
  const _ChallengeWordCard({
    required this.index,
    required this.word,
    required this.isCompleted,
    required this.onComplete,
    required this.onToggleSaved,
    required this.onOpenDetails,
  });

  final int index;
  final WordEntry word;
  final bool isCompleted;
  final VoidCallback onComplete;
  final VoidCallback onToggleSaved;
  final VoidCallback onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.lexivoColors;
    final example = word.allExamples.isNotEmpty ? word.allExamples.first : null;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: LexivoRadii.lgAll,
        side: BorderSide(
          color: isCompleted ? semantics.success : scheme.outlineVariant,
          width: isCompleted ? 1.6 : 1.0,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(LexivoSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: isCompleted
                      ? semantics.success
                      : scheme.primaryContainer,
                  foregroundColor: isCompleted
                      ? scheme.onPrimary
                      : scheme.onPrimaryContainer,
                  child: isCompleted
                      ? const Icon(Icons.check, size: 16)
                      : Text(
                          '$index',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                const SizedBox(width: LexivoSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: LexivoSpacing.xs,
                        runSpacing: LexivoSpacing.xxs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            word.term,
                            style: theme.textTheme.titleLarge,
                          ),
                          Chip(
                            label: Text(word.partOfSpeech),
                            visualDensity: VisualDensity.compact,
                          ),
                          Chip(
                            label: Text(word.category.label),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                      ),
                      if (word.phonetic.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          word.phonetic,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  tooltip:
                      word.isSaved ? 'Remove bookmark' : 'Bookmark word',
                  onPressed: onToggleSaved,
                  icon: Icon(
                    word.isSaved ? Icons.bookmark : Icons.bookmark_border,
                    color:
                        word.isSaved ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: LexivoSpacing.sm),
            Text(
              word.definition,
              style: theme.textTheme.bodyLarge,
            ),
            if (word.simpleExplanation.isNotEmpty) ...[
              const SizedBox(height: LexivoSpacing.xs),
              Text(
                word.simpleExplanation,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            if (example != null) ...[
              const SizedBox(height: LexivoSpacing.sm),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(LexivoSpacing.sm),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                  borderRadius: LexivoRadii.mdAll,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Example',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '"${example.sentence}"',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    if (example.explanation.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        example.explanation,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: LexivoSpacing.md),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: LexivoSpacing.xs,
              runSpacing: LexivoSpacing.xs,
              children: [
                TextButton.icon(
                  onPressed: onOpenDetails,
                  icon: const Icon(Icons.menu_book_outlined, size: 18),
                  label: const Text('Details'),
                ),
                isCompleted
                    ? OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: semantics.success,
                          side: BorderSide(color: semantics.success),
                        ),
                        onPressed: null,
                        icon: const Icon(Icons.check_circle, size: 18),
                        label: const Text('Completed'),
                      )
                    : FilledButton.icon(
                        onPressed: onComplete,
                        icon: const Icon(Icons.check, size: 18),
                        label: const Text('Mark Complete'),
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
