import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../theme/lexivo_spacing.dart';
import '../theme/lexivo_theme.dart';

class WordCard extends StatelessWidget {
  const WordCard({
    super.key,
    required this.word,
    required this.onTap,
    required this.onToggleSaved,
    required this.onToggleMastered,
  });

  final WordEntry word;
  final VoidCallback onTap;
  final VoidCallback onToggleSaved;
  final VoidCallback onToggleMastered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.lexivoColors;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            LexivoSpacing.md,
            LexivoSpacing.sm + 2,
            LexivoSpacing.xs,
            LexivoSpacing.sm + 2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: LexivoSpacing.xs,
                          runSpacing: LexivoSpacing.xxs,
                          children: [
                            Text(
                              word.term,
                              style: theme.textTheme.titleMedium,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: LexivoSpacing.xs,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.secondaryContainer,
                                borderRadius: LexivoRadii.pillAll,
                              ),
                              child: Text(
                                word.partOfSpeech,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSecondaryContainer,
                                ),
                              ),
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
                    tooltip: word.isMastered
                        ? 'Mark as learning'
                        : 'Mark as mastered',
                    visualDensity: VisualDensity.compact,
                    onPressed: onToggleMastered,
                    icon: Icon(
                      word.isMastered
                          ? Icons.check_circle
                          : Icons.check_circle_outline,
                      color: word.isMastered
                          ? semantics.success
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  IconButton(
                    tooltip:
                        word.isSaved ? 'Remove bookmark' : 'Bookmark word',
                    visualDensity: VisualDensity.compact,
                    onPressed: onToggleSaved,
                    icon: Icon(
                      word.isSaved ? Icons.bookmark : Icons.bookmark_border,
                      color: word.isSaved
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: LexivoSpacing.xs),
              Padding(
                padding: const EdgeInsets.only(right: LexivoSpacing.sm),
                child: Text(
                  word.definition,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
