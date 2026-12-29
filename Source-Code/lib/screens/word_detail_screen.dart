import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/word_entry.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../theme/lexivo_theme.dart';
import '../widgets/add_word_sheet.dart';
import '../widgets/responsive_layout.dart';
import 'search_screen.dart';

/// Detailed view of a single vocabulary entry showing meaning, pronunciation,
/// part of speech, interactive difficulty selector, example usage, and synonyms.
class WordDetailScreen extends StatefulWidget {
  const WordDetailScreen({
    super.key,
    required this.service,
    required this.wordId,
  });

  final LexiconService service;
  final String wordId;

  @override
  State<WordDetailScreen> createState() => _WordDetailScreenState();
}

class _WordDetailScreenState extends State<WordDetailScreen> {
  LexiconService get service => widget.service;
  String get wordId => widget.wordId;

  @override
  void initState() {
    super.initState();
    final word = service.findById(wordId);
    if (word != null && service.settings.autoPronounceEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) service.speak(word.term);
      });
    }
  }

  @override
  void dispose() {
    service.stopSpeaking();
    super.dispose();
  }

  Future<void> _confirmDelete(BuildContext context, String term) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete word?'),
        content: Text('Remove "$term" from your Lexivo library?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      service.removeWord(wordId);
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Deleted "$term".')),
      );
    }
  }

  Future<void> _copyEntry(
    BuildContext context,
    WordEntry word,
  ) async {
    final buffer = StringBuffer('${word.term} (${word.partOfSpeech})');
    if (word.phonetic.isNotEmpty) {
      buffer.write(' ${word.phonetic}');
    }
    buffer.write('\nDifficulty: ${word.difficulty.label}');
    buffer.write('\nMeaning: ${word.definition}');
    if (word.example.isNotEmpty) {
      buffer.write('\nExample: "${word.example}"');
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Copied "${word.term}" to clipboard.')),
      );
    }
  }

  Future<void> _pronounceWord(BuildContext context, String term) async {
    final ok = await service.speak(term);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Pronunciation is unavailable on this device.'),
          ),
        );
    }
  }

  Color _difficultyColor(BuildContext context, WordDifficulty difficulty) {
    final semantics = context.lexivoColors;
    return switch (difficulty) {
      WordDifficulty.beginner => semantics.success,
      WordDifficulty.intermediate => semantics.warning,
      WordDifficulty.advanced => Theme.of(context).colorScheme.error,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final word = service.findById(wordId);
        if (word == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Word Details')),
            body: const Center(
              child: Text('This word is no longer in your library.'),
            ),
          );
        }

        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final semantics = context.lexivoColors;
        final diffColor = _difficultyColor(context, word.difficulty);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Word Details'),
            actions: [
              IconButton(
                tooltip: 'Copy word',
                onPressed: () => _copyEntry(context, word),
                icon: const Icon(Icons.copy_outlined),
              ),
              IconButton(
                tooltip: 'Edit word',
                onPressed: () => AddWordSheet.show(
                  context,
                  initialWord: word,
                  onSave: ({
                    required term,
                    required phonetic,
                    required partOfSpeech,
                    required definition,
                    required example,
                    required simpleExplanation,
                    required difficulty,
                    required category,
                    required synonyms,
                  }) {
                    final trimmedExample = example.trim();
                    final trimmedExplanation = simpleExplanation.trim();
                    final updatedExamples = word.examples.isNotEmpty
                        ? [
                            WordExample(
                              sentence: trimmedExample.isNotEmpty
                                  ? trimmedExample
                                  : word.examples.first.sentence,
                              explanation: trimmedExplanation.isNotEmpty
                                  ? trimmedExplanation
                                  : word.examples.first.explanation,
                            ),
                            ...word.examples.skip(1),
                          ]
                        : (trimmedExample.isEmpty
                            ? const <WordExample>[]
                            : [
                                WordExample(
                                  sentence: trimmedExample,
                                  explanation: trimmedExplanation,
                                ),
                              ]);
                    service.updateWord(
                      word.copyWith(
                        term: term,
                        phonetic: phonetic,
                        partOfSpeech: partOfSpeech,
                        definition: definition,
                        example: example,
                        simpleExplanation: trimmedExplanation,
                        examples: updatedExamples,
                        difficulty: difficulty,
                        category: category,
                        synonyms: synonyms,
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Updated "$term".')),
                    );
                  },
                ),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete word',
                onPressed: () => _confirmDelete(context, word.term),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          body: ResponsiveContent(
            maxWidth: LexivoBreakpoints.maxReadingWidth,
            child: ListView(
              padding: const EdgeInsets.all(LexivoSpacing.lg),
              children: [
                // Hero Header with term, part of speech, difficulty, pronunciation
                Container(
                  padding: const EdgeInsets.all(LexivoSpacing.xl),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: LexivoSpacing.xs,
                        runSpacing: LexivoSpacing.xs,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: LexivoSpacing.sm,
                              vertical: LexivoSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.onPrimaryContainer
                                  .withValues(alpha: 0.12),
                              borderRadius: LexivoRadii.pillAll,
                            ),
                            child: Text(
                              word.partOfSpeech,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: LexivoSpacing.sm,
                              vertical: LexivoSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.onPrimaryContainer
                                  .withValues(alpha: 0.12),
                              borderRadius: LexivoRadii.pillAll,
                            ),
                            child: Text(
                              word.category.label,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: LexivoSpacing.sm,
                              vertical: LexivoSpacing.xxs,
                            ),
                            decoration: BoxDecoration(
                              color: diffColor.withValues(alpha: 0.16),
                              borderRadius: LexivoRadii.pillAll,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.signal_cellular_alt,
                                  size: 14,
                                  color: diffColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  word.difficulty.label,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: diffColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: LexivoSpacing.sm),
                      Text(
                        word.term,
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: LexivoSpacing.xs),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              word.phonetic.isNotEmpty
                                  ? word.phonetic
                                  : 'Pronunciation not set',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: scheme.onPrimaryContainer
                                    .withValues(alpha: 0.85),
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          IconButton.filledTonal(
                            tooltip: 'Pronounce word',
                            onPressed: () => _pronounceWord(context, word.term),
                            icon: const Icon(
                              Icons.volume_up_outlined,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: LexivoSpacing.md),

                // Save & Mastered Controls
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final wasSaved = word.isSaved;
                          service.toggleSaved(word.id);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  wasSaved
                                      ? 'Removed "${word.term}" from bookmarks.'
                                      : 'Saved "${word.term}" to bookmarks.',
                                ),
                                action: SnackBarAction(
                                  label: 'Undo',
                                  onPressed: () =>
                                      service.setSaved(word.id, wasSaved),
                                ),
                              ),
                            );
                        },
                        icon: Icon(
                          word.isSaved ? Icons.bookmark : Icons.bookmark_border,
                        ),
                        label: Text(word.isSaved ? 'Saved' : 'Save Word'),
                      ),
                    ),
                    const SizedBox(width: LexivoSpacing.sm),
                    Expanded(
                      child: FilledButton.icon(
                        style: word.isMastered
                            ? FilledButton.styleFrom(
                                backgroundColor: semantics.success,
                                foregroundColor: scheme.onPrimary,
                              )
                            : null,
                        onPressed: () => service.toggleMastered(word.id),
                        icon: Icon(
                          word.isMastered
                              ? Icons.check_circle
                              : Icons.check_circle_outline,
                        ),
                        label: Text(
                          word.isMastered ? 'Mastered' : 'Mark Mastered',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: LexivoSpacing.xl),

                // Meaning Section
                Text(
                  'MEANING',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: LexivoSpacing.xs),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(LexivoSpacing.md),
                    child: Text(
                      word.definition,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                ),
                if (word.simpleExplanation.isNotEmpty) ...[
                  const SizedBox(height: LexivoSpacing.lg),
                  Text(
                    'SIMPLE EXPLANATION',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: semantics.info,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: LexivoSpacing.xs),
                  Container(
                    padding: const EdgeInsets.all(LexivoSpacing.md),
                    decoration: BoxDecoration(
                      color: semantics.infoContainer,
                      borderRadius: LexivoRadii.lgAll,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          color: semantics.onInfoContainer,
                          size: 20,
                        ),
                        const SizedBox(width: LexivoSpacing.sm),
                        Expanded(
                          child: Text(
                            word.simpleExplanation,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: semantics.onInfoContainer,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: LexivoSpacing.lg),

                // Quick Facts Grid (Pronunciation, Part of Speech, Difficulty)
                Text(
                  'WORD PROFILE',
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _InfoTile(
                                label: 'Part of speech',
                                value: word.partOfSpeech,
                                icon: Icons.label_outline,
                              ),
                            ),
                            const SizedBox(width: LexivoSpacing.sm),
                            Expanded(
                              child: _InfoTile(
                                label: 'Pronunciation',
                                value: word.phonetic.isNotEmpty
                                    ? word.phonetic
                                    : '—',
                                icon: Icons.graphic_eq,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: LexivoSpacing.lg),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Word difficulty',
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            const SizedBox(width: LexivoSpacing.xs),
                            Text(
                              '${word.difficulty.level}/3 · ${word.difficulty.label}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: diffColor,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: LexivoSpacing.xs),
                        Row(
                          children: List.generate(3, (index) {
                            final filled = index < word.difficulty.level;
                            return Expanded(
                              child: Container(
                                height: 6,
                                margin: EdgeInsets.only(
                                  right: index < 2 ? LexivoSpacing.xs : 0,
                                ),
                                decoration: BoxDecoration(
                                  color: filled
                                      ? diffColor
                                      : scheme.outlineVariant,
                                  borderRadius: LexivoRadii.pillAll,
                                ),
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: LexivoSpacing.sm),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<WordDifficulty>(
                            segments: WordDifficulty.values
                                .map(
                                  (diff) => ButtonSegment(
                                    value: diff,
                                    label: Text(diff.label),
                                  ),
                                )
                                .toList(growable: false),
                            selected: {word.difficulty},
                            onSelectionChanged: (selection) {
                              if (selection.isNotEmpty) {
                                service.setWordDifficulty(
                                  word.id,
                                  selection.first,
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if (word.allExamples.isNotEmpty) ...[
                  const SizedBox(height: LexivoSpacing.lg),
                  Text(
                    'EXAMPLES & USAGE',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: LexivoSpacing.xs),
                  for (var i = 0; i < word.allExamples.length; i++) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(LexivoSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CircleAvatar(
                                  radius: 12,
                                  backgroundColor: scheme.primaryContainer,
                                  foregroundColor: scheme.onPrimaryContainer,
                                  child: Text(
                                    '${i + 1}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: scheme.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: LexivoSpacing.sm),
                                Expanded(
                                  child: Text(
                                    '"${word.allExamples[i].sentence}"',
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Copy example ${i + 1}',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () async {
                                    await Clipboard.setData(
                                      ClipboardData(
                                        text: word.allExamples[i].sentence,
                                      ),
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Example copied to clipboard.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.copy_outlined,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
                            if (word.allExamples[i].explanation.isNotEmpty) ...[
                              const SizedBox(height: LexivoSpacing.xs),
                              Padding(
                                padding: const EdgeInsets.only(left: 36),
                                child: Text(
                                  'Why it works: ${word.allExamples[i].explanation}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (i < word.allExamples.length - 1)
                      const SizedBox(height: LexivoSpacing.xs),
                  ],
                ],
                if (word.synonyms.isNotEmpty) ...[
                  const SizedBox(height: LexivoSpacing.lg),
                  Text(
                    'SYNONYMS',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.primary,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: LexivoSpacing.xs),
                  Wrap(
                    spacing: LexivoSpacing.xs,
                    runSpacing: LexivoSpacing.xs,
                    children: word.synonyms
                        .map(
                          (syn) => ActionChip(
                            label: Text(syn),
                            avatar: const Icon(Icons.search, size: 16),
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => SearchScreen(
                                  service: service,
                                  initialQuery: syn,
                                  autofocus: false,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(growable: false),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 15, color: scheme.primary),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall,
        ),
      ],
    );
  }
}
