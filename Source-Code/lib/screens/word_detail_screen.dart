import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/lexicon_service.dart';
import '../widgets/add_word_sheet.dart';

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
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                color: scheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Chip(
                        label: Text(word.partOfSpeech),
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        word.term,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      if (word.phonetic.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          word.phonetic,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: scheme.onPrimaryContainer
                                .withValues(alpha: 0.8),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => service.toggleMastered(word.id),
                      icon: Icon(
                        word.isMastered
                            ? Icons.check_circle
                            : Icons.check_circle_outline,
                      ),
                      label: Text(word.isMastered ? 'Mastered' : 'Mark Mastered'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Definition',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                word.definition,
                style: theme.textTheme.bodyLarge,
              ),
              if (word.example.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text(
                  'Example',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '"${word.example}"',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
              if (word.synonyms.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text(
                  'Synonyms',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: word.synonyms
                      .map((syn) => Chip(label: Text(syn)))
                      .toList(growable: false),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
