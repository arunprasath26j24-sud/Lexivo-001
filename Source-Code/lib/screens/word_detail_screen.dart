import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../theme/lexivo_theme.dart';
import '../widgets/add_word_sheet.dart';
import '../widgets/responsive_layout.dart';

class WordDetailScreen extends StatelessWidget {
  const WordDetailScreen({
    super.key,
    required this.service,
    required this.wordId,
  });

  final LexiconService service;
  final String wordId;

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
    String term,
    String definition,
    String example,
  ) async {
    final buffer = StringBuffer('$term — $definition');
    if (example.isNotEmpty) {
      buffer.write('\nExample: $example');
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Copied "$term" to clipboard.')),
      );
    }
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

        return Scaffold(
          appBar: AppBar(
            title: const Text('Word Details'),
            actions: [
              IconButton(
                tooltip: 'Copy word',
                onPressed: () => _copyEntry(
                  context,
                  word.term,
                  word.definition,
                  word.example,
                ),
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
                    required synonyms,
                  }) {
                    service.updateWord(
                      word.copyWith(
                        term: term,
                        phonetic: phonetic,
                        partOfSpeech: partOfSpeech,
                        definition: definition,
                        example: example,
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: LexivoSpacing.sm,
                          vertical: LexivoSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color:
                              scheme.onPrimaryContainer.withValues(alpha: 0.1),
                          borderRadius: LexivoRadii.pillAll,
                        ),
                        child: Text(
                          word.partOfSpeech,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: LexivoSpacing.sm),
                      Text(
                        word.term,
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      if (word.phonetic.isNotEmpty) ...[
                        const SizedBox(height: LexivoSpacing.xxs),
                        Text(
                          word.phonetic,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onPrimaryContainer
                                .withValues(alpha: 0.8),
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: LexivoSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => service.toggleSaved(word.id),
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
                Text(
                  'DEFINITION',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: LexivoSpacing.xs),
                Text(
                  word.definition,
                  style: theme.textTheme.bodyLarge,
                ),
                if (word.example.isNotEmpty) ...[
                  const SizedBox(height: LexivoSpacing.xl),
                  Text(
                    'EXAMPLE',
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
                        '"${word.example}"',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),
                ],
                if (word.synonyms.isNotEmpty) ...[
                  const SizedBox(height: LexivoSpacing.xl),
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
                        .map((syn) => Chip(label: Text(syn)))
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
