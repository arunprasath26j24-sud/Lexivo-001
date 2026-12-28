import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/word_card.dart';
import 'word_detail_screen.dart';

/// Dedicated screen for managing bookmarked / favourite vocabulary words.
class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({
    super.key,
    required this.service,
    this.onPracticeSaved,
  });

  final LexiconService service;
  final VoidCallback? onPracticeSaved;

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  final _searchController = TextEditingController();
  LexivoCategory? _selectedCategory;
  bool _sortAlphabetically = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openWordDetail(String wordId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordDetailScreen(
          service: widget.service,
          wordId: wordId,
        ),
      ),
    );
  }

  void _removeBookmark(WordEntry word) {
    widget.service.setSaved(word.id, false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${word.term}" from bookmarks.'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.service.setSaved(word.id, true),
          ),
        ),
      );
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all bookmarks?'),
        content: Text(
          'Remove all ${widget.service.savedCount} saved words from your favourites list?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final removedIds = widget.service.clearAllSaved();
      if (removedIds.isEmpty) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Cleared ${removedIds.length} bookmarked words.'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => widget.service.restoreSaved(removedIds),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final totalSaved = widget.service.savedCount;
        final query = _searchController.text.trim();
        final saved = widget.service.searchWords(
          query: query,
          filter: LibraryFilter.saved,
          category: _selectedCategory,
          sortAlphabetically: _sortAlphabetically,
        );
        final hasFilter = query.isNotEmpty || _selectedCategory != null;

        return Scaffold(
          appBar: AppBar(
            title: Text('Bookmarks ($totalSaved)'),
            actions: [
              IconButton(
                tooltip: _sortAlphabetically
                    ? 'Sort by default order'
                    : 'Sort A–Z',
                onPressed: () => setState(
                  () => _sortAlphabetically = !_sortAlphabetically,
                ),
                icon: Icon(
                  _sortAlphabetically
                      ? Icons.sort_by_alpha
                      : Icons.format_list_bulleted,
                ),
              ),
              if (totalSaved > 0)
                IconButton(
                  tooltip: 'Clear all bookmarks',
                  onPressed: _confirmClearAll,
                  icon: const Icon(Icons.bookmark_remove_outlined),
                ),
            ],
          ),
          body: ResponsiveContent(
            maxWidth: LexivoBreakpoints.maxReadingWidth,
            child: totalSaved == 0
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(LexivoSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bookmark_border,
                            size: 64,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: LexivoSpacing.md),
                          Text(
                            'No bookmarked words yet',
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: LexivoSpacing.xs),
                          Text(
                            'Tap the bookmark icon on any word card or detail screen to save your favourites here.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: LexivoSpacing.lg),
                          FilledButton.icon(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.arrow_back),
                            label: const Text('Browse vocabulary'),
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          LexivoSpacing.md,
                          LexivoSpacing.sm,
                          LexivoSpacing.md,
                          LexivoSpacing.xs,
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Search bookmarked words...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: query.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Clear search',
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.close),
                                  ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: LexivoSpacing.md,
                            vertical: LexivoSpacing.xxs,
                          ),
                          child: Row(
                            children: [
                              FilterChip(
                                label: const Text('All'),
                                selected: _selectedCategory == null,
                                onSelected: (_) =>
                                    setState(() => _selectedCategory = null),
                              ),
                              const SizedBox(width: LexivoSpacing.xs),
                              ...LexivoCategory.values.map(
                                (category) => Padding(
                                  padding: const EdgeInsets.only(
                                    right: LexivoSpacing.xs,
                                  ),
                                  child: FilterChip(
                                    label: Text(category.label),
                                    selected: _selectedCategory == category,
                                    onSelected: (selected) => setState(
                                      () => _selectedCategory =
                                          selected ? category : null,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(),
                      Expanded(
                        child: saved.isEmpty
                            ? Center(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.all(LexivoSpacing.xl),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'No saved words match your filter.',
                                        style: theme.textTheme.bodyLarge,
                                      ),
                                      if (hasFilter) ...[
                                        const SizedBox(
                                          height: LexivoSpacing.sm,
                                        ),
                                        OutlinedButton(
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(
                                              () => _selectedCategory = null,
                                            );
                                          },
                                          child: const Text('Reset filter'),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  LexivoSpacing.md,
                                  LexivoSpacing.sm,
                                  LexivoSpacing.md,
                                  96,
                                ),
                                itemCount: saved.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: LexivoSpacing.xs),
                                itemBuilder: (context, index) {
                                  final word = saved[index];
                                  return Dismissible(
                                    key: ValueKey('bookmark_${word.id}'),
                                    direction: DismissDirection.endToStart,
                                    background: Container(
                                      alignment: Alignment.centerRight,
                                      padding: const EdgeInsets.only(
                                        right: LexivoSpacing.lg,
                                      ),
                                      decoration: BoxDecoration(
                                        color: scheme.errorContainer,
                                        borderRadius: LexivoRadii.lgAll,
                                      ),
                                      child: Icon(
                                        Icons.bookmark_remove_outlined,
                                        color: scheme.onErrorContainer,
                                      ),
                                    ),
                                    onDismissed: (_) => _removeBookmark(word),
                                    child: WordCard(
                                      word: word,
                                      onTap: () => _openWordDetail(word.id),
                                      onToggleSaved: () =>
                                          _removeBookmark(word),
                                      onToggleMastered: () => widget.service
                                          .toggleMastered(word.id),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
          ),
          floatingActionButton: totalSaved > 0 && widget.onPracticeSaved != null
              ? FloatingActionButton.extended(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onPracticeSaved!();
                  },
                  icon: const Icon(Icons.style_outlined),
                  label: const Text('Practice Saved'),
                )
              : null,
        );
      },
    );
  }
}
