import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../theme/lexivo_theme.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/word_card.dart';
import 'word_detail_screen.dart';

/// Dedicated Saved Words screen where users can view, search, filter,
/// manage, and revisit their bookmarked vocabulary.
class SavedWordsScreen extends StatefulWidget {
  const SavedWordsScreen({
    super.key,
    required this.service,
    this.onPracticeSaved,
  });

  final LexiconService service;
  final VoidCallback? onPracticeSaved;

  @override
  State<SavedWordsScreen> createState() => _SavedWordsScreenState();
}

class _SavedWordsScreenState extends State<SavedWordsScreen> {
  final _searchController = TextEditingController();
  LexivoCategory? _selectedCategory;
  bool? _masteredFilter; // null = All, false = Learning, true = Mastered
  bool _sortAlphabetically = false;
  int _revisitIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openWordDetail(String wordId) {
    widget.service.markRevisited(wordId);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordDetailScreen(
          service: widget.service,
          wordId: wordId,
        ),
      ),
    );
  }

  void _revisitNextSaved(List<WordEntry> saved) {
    if (saved.isEmpty) return;
    final word = saved[_revisitIndex % saved.length];
    _revisitIndex += 1;
    _openWordDetail(word.id);
  }

  void _removeBookmark(WordEntry word) {
    widget.service.setSaved(word.id, false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${word.term}" from saved words.'),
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
        title: const Text('Clear all saved words?'),
        content: Text(
          'Remove all ${widget.service.savedCount} bookmarked words from your saved list?',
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
            content: Text('Cleared ${removedIds.length} saved words.'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => widget.service.restoreSaved(removedIds),
            ),
          ),
        );
    }
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _selectedCategory = null;
      _masteredFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.lexivoColors;

    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final allSaved = widget.service.savedWords;
        final totalSaved = allSaved.length;
        final savedMastered = allSaved.where((w) => w.isMastered).length;
        final savedLearning = totalSaved - savedMastered;
        final recentlyRevisited = widget.service.recentlyRevisitedSavedWords;

        final query = _searchController.text.trim();
        var filtered = widget.service.searchWords(
          query: query,
          filter: LibraryFilter.saved,
          category: _selectedCategory,
          sortAlphabetically: _sortAlphabetically,
        );
        if (_masteredFilter != null) {
          filtered = filtered
              .where((w) => w.isMastered == _masteredFilter)
              .toList(growable: false);
        }

        final hasFilter = query.isNotEmpty ||
            _selectedCategory != null ||
            _masteredFilter != null;

        return Scaffold(
          appBar: AppBar(
            title: Text('Saved Words ($totalSaved)'),
            actions: [
              if (totalSaved > 0)
                IconButton(
                  tooltip: 'Revisit next saved word',
                  onPressed: () => _revisitNextSaved(allSaved),
                  icon: const Icon(Icons.play_circle_outline),
                ),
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
                  tooltip: 'Clear all saved words',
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
                            'No saved words yet',
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: LexivoSpacing.xs),
                          Text(
                            'Tap the bookmark icon on any word card or detail screen to save and revisit your favourites here.',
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
                      // Summary header with revisit CTA
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          LexivoSpacing.md,
                          LexivoSpacing.sm,
                          LexivoSpacing.md,
                          LexivoSpacing.xs,
                        ),
                        child: Card(
                          color: scheme.primaryContainer.withValues(alpha: 0.45),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: LexivoSpacing.md,
                              vertical: LexivoSpacing.sm,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _MiniStat(
                                    label: 'Saved',
                                    value: '$totalSaved',
                                    color: scheme.primary,
                                  ),
                                ),
                                Expanded(
                                  child: _MiniStat(
                                    label: 'Learning',
                                    value: '$savedLearning',
                                    color: semantics.warning,
                                  ),
                                ),
                                Expanded(
                                  child: _MiniStat(
                                    label: 'Mastered',
                                    value: '$savedMastered',
                                    color: semantics.success,
                                  ),
                                ),
                                FilledButton.tonalIcon(
                                  onPressed: () => _revisitNextSaved(allSaved),
                                  icon: const Icon(Icons.replay, size: 16),
                                  label: const Text('Revisit'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (recentlyRevisited.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            LexivoSpacing.md,
                            LexivoSpacing.xs,
                            LexivoSpacing.md,
                            0,
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'RECENTLY REVISITED',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.primary,
                                letterSpacing: 1.0,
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
                              children: recentlyRevisited
                                  .map(
                                    (word) => Padding(
                                      padding: const EdgeInsets.only(
                                        right: LexivoSpacing.xs,
                                      ),
                                      child: ActionChip(
                                        avatar: const Icon(
                                          Icons.history,
                                          size: 16,
                                        ),
                                        label: Text(word.term),
                                        onPressed: () =>
                                            _openWordDetail(word.id),
                                      ),
                                    ),
                                  )
                                  .toList(growable: false),
                            ),
                          ),
                        ),
                      ],
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          LexivoSpacing.md,
                          LexivoSpacing.xs,
                          LexivoSpacing.md,
                          LexivoSpacing.xs,
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Search saved words...',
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
                              ChoiceChip(
                                label: const Text('All'),
                                selected: _masteredFilter == null,
                                onSelected: (_) =>
                                    setState(() => _masteredFilter = null),
                              ),
                              const SizedBox(width: LexivoSpacing.xs),
                              ChoiceChip(
                                label: Text('Learning ($savedLearning)'),
                                selected: _masteredFilter == false,
                                onSelected: (_) =>
                                    setState(() => _masteredFilter = false),
                              ),
                              const SizedBox(width: LexivoSpacing.xs),
                              ChoiceChip(
                                label: Text('Mastered ($savedMastered)'),
                                selected: _masteredFilter == true,
                                onSelected: (_) =>
                                    setState(() => _masteredFilter = true),
                              ),
                              const SizedBox(width: LexivoSpacing.sm),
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
                        child: filtered.isEmpty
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
                                          onPressed: _resetFilters,
                                          child: const Text('Reset filters'),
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
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: LexivoSpacing.xs),
                                itemBuilder: (context, index) {
                                  final word = filtered[index];
                                  return Dismissible(
                                    key: ValueKey('saved_${word.id}'),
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

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall,
        ),
      ],
    );
  }
}
