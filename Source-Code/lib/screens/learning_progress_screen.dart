import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../theme/lexivo_theme.dart';
import '../widgets/responsive_layout.dart';
import 'daily_challenge_screen.dart';
import 'learning_history_screen.dart';
import 'quiz_screen.dart';

/// Learning progress dashboard showing completed quizzes, correct answers,
/// learned words, accuracy statistics, category mastery, and recent quizzes.
class LearningProgressScreen extends StatelessWidget {
  const LearningProgressScreen({
    super.key,
    required this.service,
    this.onOpenPractice,
  });

  final LexiconService service;
  final VoidCallback? onOpenPractice;

  Future<void> _confirmResetStats(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset progress stats?'),
        content: const Text(
          'This clears quiz history, accuracy stats, and today\'s review counts. Your saved vocabulary words stay intact.',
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
      service.resetProgressStats();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Progress statistics reset.')),
      );
    }
  }

  String _formatAttemptTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')} · $hour:$minute';
  }

  Color _categoryColor(BuildContext context, LexivoCategory category) {
    final scheme = Theme.of(context).colorScheme;
    final semantics = context.lexivoColors;
    return switch (category) {
      LexivoCategory.dailyLife => semantics.warning,
      LexivoCategory.education => semantics.info,
      LexivoCategory.business => scheme.primary,
      LexivoCategory.technology => semantics.success,
      LexivoCategory.communication => scheme.tertiary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.lexivoColors;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final accuracyPercent = (service.quizAccuracy * 100).round();
        final masteryPercent = (service.masteryRate * 100).round();
        final hasQuizzes = service.quizzesCompleted > 0;
        final history = service.quizHistory;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Learning Progress'),
            actions: [
              IconButton(
                tooltip: 'Learning history',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => LearningHistoryScreen(service: service),
                  ),
                ),
                icon: const Icon(Icons.history),
              ),
              IconButton(
                tooltip: 'Reset progress stats',
                onPressed: () => _confirmResetStats(context),
                icon: const Icon(Icons.restart_alt),
              ),
            ],
          ),
          body: ResponsiveContent(
            maxWidth: LexivoBreakpoints.maxReadingWidth,
            child: ListView(
              padding: const EdgeInsets.all(LexivoSpacing.md),
              children: [
                // 1. Accuracy Hero Card
                Container(
                  padding: const EdgeInsets.all(LexivoSpacing.lg),
                  decoration: BoxDecoration(
                    borderRadius: LexivoRadii.xlAll,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        scheme.primaryContainer,
                        Color.lerp(
                          scheme.primaryContainer,
                          scheme.secondaryContainer,
                          0.45,
                        )!,
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 82,
                            height: 82,
                            child: CircularProgressIndicator(
                              value: hasQuizzes ? service.quizAccuracy : 0,
                              strokeWidth: 8,
                              backgroundColor: scheme.onPrimaryContainer
                                  .withValues(alpha: 0.14),
                              color: accuracyPercent >= 80 && hasQuizzes
                                  ? semantics.success
                                  : scheme.primary,
                            ),
                          ),
                          Text(
                            hasQuizzes ? '$accuracyPercent%' : '—',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: scheme.onPrimaryContainer,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: LexivoSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'QUIZ ACCURACY',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onPrimaryContainer
                                    .withValues(alpha: 0.8),
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              hasQuizzes
                                  ? '${service.quizCorrectTotal} of ${service.quizAttemptedTotal} correct'
                                  : 'Complete a quiz to track accuracy',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              hasQuizzes
                                  ? 'Best score: ${service.quizBestScorePercent}%'
                                  : 'Start with a quick 5-question quiz below.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onPrimaryContainer
                                    .withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: LexivoSpacing.md),

                // 2. KPI Summary Grid (Completed quizzes, Correct answers, Learned words, Daily goal)
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.quiz_outlined,
                        color: scheme.primary,
                        label: 'Completed quizzes',
                        value: '${service.quizzesCompleted}',
                      ),
                    ),
                    const SizedBox(width: LexivoSpacing.sm),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.check_circle_outline,
                        color: semantics.success,
                        label: 'Correct answers',
                        value: '${service.quizCorrectTotal}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LexivoSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.school_outlined,
                        color: semantics.info,
                        label: 'Learned words',
                        value: '${service.masteredCount}/${service.totalCount}',
                      ),
                    ),
                    const SizedBox(width: LexivoSpacing.sm),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.track_changes,
                        color: semantics.warning,
                        label: 'Reviewed today',
                        value:
                            '${service.reviewedToday}/${service.settings.dailyGoal}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LexivoSpacing.lg),

                // 3. Mastery & Daily Goal Bars
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(LexivoSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ProgressRow(
                          label: 'Overall mastery',
                          valueLabel:
                              '${service.masteredCount} of ${service.totalCount} words ($masteryPercent%)',
                          progress: service.masteryRate,
                          color: semantics.success,
                        ),
                        const SizedBox(height: LexivoSpacing.md),
                        _ProgressRow(
                          label: 'Daily review goal',
                          valueLabel:
                              '${service.reviewedToday}/${service.settings.dailyGoal} reviewed',
                          progress: service.dailyProgress,
                          color: scheme.primary,
                        ),
                        const SizedBox(height: LexivoSpacing.md),
                        _ProgressRow(
                          label: 'Daily challenge',
                          valueLabel:
                              '${service.dailyChallengeCompletedCount}/${service.dailyChallengeTotalCount} words',
                          progress: service.dailyChallengeProgress,
                          color: semantics.warning,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: LexivoSpacing.lg),

                // 4. Category Mastery Breakdown
                Text(
                  'CATEGORY MASTERY',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: LexivoSpacing.xs),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(LexivoSpacing.md),
                    child: Column(
                      children: [
                        for (var i = 0;
                            i < LexivoCategory.values.length;
                            i++) ...[
                          Builder(
                            builder: (context) {
                              final category = LexivoCategory.values[i];
                              final total = service.countByCategory(category);
                              final mastered =
                                  service.masteredCountByCategory(category);
                              final ratio =
                                  total == 0 ? 0.0 : mastered / total;
                              return _ProgressRow(
                                label: category.label,
                                valueLabel: '$mastered/$total mastered',
                                progress: ratio,
                                color: _categoryColor(context, category),
                              );
                            },
                          ),
                          if (i < LexivoCategory.values.length - 1)
                            const SizedBox(height: LexivoSpacing.md),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: LexivoSpacing.lg),

                // 5. Recent Quiz History
                Text(
                  'RECENT QUIZZES',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: LexivoSpacing.xs),
                if (history.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(LexivoSpacing.lg),
                      child: Column(
                        children: [
                          Icon(
                            Icons.history_edu,
                            size: 36,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: LexivoSpacing.xs),
                          const Text('No completed quizzes yet.'),
                          const SizedBox(height: LexivoSpacing.sm),
                          FilledButton.tonalIcon(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => QuizScreen(service: service),
                              ),
                            ),
                            icon: const Icon(Icons.quiz_outlined, size: 18),
                            label: const Text('Start a quiz'),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < history.length; i++) ...[
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: history[i].percent >= 80
                                  ? semantics.successContainer
                                  : scheme.primaryContainer,
                              foregroundColor: history[i].percent >= 80
                                  ? semantics.onSuccessContainer
                                  : scheme.onPrimaryContainer,
                              child: Text(
                                '${history[i].percent}%',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: history[i].percent >= 80
                                      ? semantics.onSuccessContainer
                                      : scheme.onPrimaryContainer,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            title: Text(
                              '${history[i].correct} / ${history[i].total} correct',
                            ),
                            subtitle:
                                Text(_formatAttemptTime(history[i].completedAt)),
                          ),
                          if (i < history.length - 1) const Divider(),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: LexivoSpacing.lg),

                // 6. Quick Actions
                Wrap(
                  spacing: LexivoSpacing.sm,
                  runSpacing: LexivoSpacing.xs,
                  children: [
                    FilledButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => QuizScreen(service: service),
                        ),
                      ),
                      icon: const Icon(Icons.quiz_outlined),
                      label: const Text('Take Quiz'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              DailyChallengeScreen(service: service),
                        ),
                      ),
                      icon: const Icon(Icons.emoji_events_outlined),
                      label: const Text('Daily Challenge'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              LearningHistoryScreen(service: service),
                        ),
                      ),
                      icon: const Icon(Icons.history),
                      label: const Text('View History'),
                    ),
                    if (onOpenPractice != null)
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context).pop();
                          onOpenPractice!();
                        },
                        icon: const Icon(Icons.style_outlined),
                        label: const Text('Practice Flashcards'),
                      ),
                  ],
                ),
                const SizedBox(height: LexivoSpacing.lg),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(LexivoSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: LexivoRadii.smAll,
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: LexivoSpacing.sm),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.label,
    required this.valueLabel,
    required this.progress,
    required this.color,
  });

  final String label;
  final String valueLabel;
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
            ),
            const SizedBox(width: LexivoSpacing.xs),
            Text(
              valueLabel,
              style: theme.textTheme.labelSmall?.copyWith(
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: LexivoSpacing.xxs + 2),
        ClipRRect(
          borderRadius: LexivoRadii.pillAll,
          child: LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            minHeight: 8,
            color: color,
          ),
        ),
      ],
    );
  }
}
