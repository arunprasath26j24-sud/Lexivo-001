import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/word_card.dart';
import 'word_detail_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.service,
    required this.filter,
    required this.onFilterChanged,
    required this.onAddWord,
    this.selectedPartOfSpeech,
    this.onPartOfSpeechChanged,
    this.selectedCategory,
    this.onCategoryChanged,
    this.initialSearchQuery = '',
    this.searchQueryVersion = 0,
  });

  final LexiconService service;
  final LibraryFilter filter;
  final ValueChanged<LibraryFilter> onFilterChanged;
  final VoidCallback onAddWord;
  final String? selectedPartOfSpeech;
  final ValueChanged<String?>? onPartOfSpeechChanged;
  final LexivoCategory? selectedCategory;
  final ValueChanged<LexivoCategory?>? onCategoryChanged;
  final String initialSearchQuery;
  final int searchQueryVersion;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  late final TextEditingController _searchController;
  String? _localSelectedPos;
  LexivoCategory? _localSelectedCategory;

  String? get _activePos =>
      widget.onPartOfSpeechChanged != null
          ? widget.selectedPartOfSpeech
          : _localSelectedPos;

  LexivoCategory? get _activeCategory =>
      widget.onCategoryChanged != null
          ? widget.selectedCategory
          : _localSelectedCategory;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialSearchQuery);
  }

  @override
  void didUpdateWidget(covariant LibraryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQueryVersion != oldWidget.searchQueryVersion) {
      _searchController.text = widget.initialSearchQuery;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setPartOfSpeech(String? pos) {
    if (widget.onPartOfSpeechChanged != null) {
      widget.onPartOfSpeechChanged!(pos);
    } else {
      setState(() => _localSelectedPos = pos);
    }
  }

  void _setCategory(LexivoCategory? category) {
    if (widget.onCategoryChanged != null) {
      widget.onCategoryChanged!(category);
    } else {
      setState(() => _localSelectedCategory = category);
    }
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

  void _clearFilters() {
    _searchController.clear();
    _setPartOfSpeech(null);
    _setCategory(null);
    widget.onFilterChanged(LibraryFilter.all);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final query = _searchController.text;
        final filtered = widget.service.filterWords(
          query: query,
          filter: widget.filter,
          partOfSpeech: _activePos,
          category: _activeCategory,
        );

        final hasActiveFilter = query.trim().isNotEmpty ||
            widget.filter != LibraryFilter.all ||
            _activePos != null ||
            _activeCategory != null;

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= LexivoBreakpoints.medium;
            final horizontalPad =
                isWide ? LexivoSpacing.xl : LexivoSpacing.md;

            return ResponsiveContent(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPad,
                      LexivoSpacing.sm,
                      horizontalPad,
                      LexivoSpacing.xs,
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Search words, definitions, or synonyms',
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
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPad,
                        vertical: LexivoSpacing.xxs,
                      ),
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: Text('All (${widget.service.totalCount})'),
                            selected: widget.filter == LibraryFilter.all,
                            onSelected: (_) =>
                                widget.onFilterChanged(LibraryFilter.all),
                          ),
                          const SizedBox(width: LexivoSpacing.xs),
                          ChoiceChip(
                            label: Text('Saved (${widget.service.savedCount})'),
                            selected: widget.filter == LibraryFilter.saved,
                            onSelected: (_) =>
                                widget.onFilterChanged(LibraryFilter.saved),
                          ),
                          const SizedBox(width: LexivoSpacing.xs),
                          ChoiceChip(
                            label: Text(
                              'Learning (${widget.service.learningCount})',
                            ),
                            selected: widget.filter == LibraryFilter.learning,
                            onSelected: (_) =>
                                widget.onFilterChanged(LibraryFilter.learning),
                          ),
                          const SizedBox(width: LexivoSpacing.xs),
                          ChoiceChip(
                            label: Text(
                              'Mastered (${widget.service.masteredCount})',
                            ),
                            selected: widget.filter == LibraryFilter.mastered,
                            onSelected: (_) =>
                                widget.onFilterChanged(LibraryFilter.mastered),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.fromLTRB(
                        horizontalPad,
                        LexivoSpacing.xxs,
                        horizontalPad,
                        LexivoSpacing.xs,
                      ),
                      child: Row(
                        children: [
                          ...LexivoCategory.values.map(
                            (category) => Padding(
                              padding: const EdgeInsets.only(
                                right: LexivoSpacing.xs,
                              ),
                              child: FilterChip(
                                label: Text(category.label),
                                selected: _activeCategory == category,
                                onSelected: (selected) =>
                                    _setCategory(selected ? category : null),
                              ),
                            ),
                          ),
                          ...LexiconService.partsOfSpeech.map(
                            (pos) => Padding(
                              padding: const EdgeInsets.only(
                                right: LexivoSpacing.xs,
                              ),
                              child: FilterChip(
                                label: Text(pos),
                                selected: _activePos == pos,
                                onSelected: (selected) =>
                                    _setPartOfSpeech(selected ? pos : null),
                              ),
                            ),
                          ),
                          if (hasActiveFilter)
                            TextButton.icon(
                              onPressed: _clearFilters,
                              icon: const Icon(Icons.filter_alt_off, size: 18),
                              label: const Text('Clear'),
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
                              padding: const EdgeInsets.all(LexivoSpacing.xl),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 48,
                                    color: scheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(height: LexivoSpacing.sm),
                                  Text(
                                    hasActiveFilter
                                        ? 'No words match your current filters.'
                                        : 'No words in your library yet.',
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                  const SizedBox(height: LexivoSpacing.md),
                                  if (hasActiveFilter)
                                    OutlinedButton(
                                      onPressed: _clearFilters,
                                      child: const Text('Reset filters'),
                                    )
                                  else
                                    FilledButton.icon(
                                      onPressed: widget.onAddWord,
                                      icon: const Icon(Icons.add),
                                      label: const Text('Add word'),
                                    ),
                                ],
                              ),
                            ),
                          )
                        : isWide
                            ? _buildResponsiveGrid(filtered, horizontalPad)
                            : ListView.separated(
                                padding: EdgeInsets.fromLTRB(
                                  horizontalPad,
                                  LexivoSpacing.sm,
                                  horizontalPad,
                                  96,
                                ),
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: LexivoSpacing.xs),
                                itemBuilder: (context, index) =>
                                    _buildDismissibleCard(
                                  context,
                                  filtered[index],
                                ),
                              ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildResponsiveGrid(List<WordEntry> filtered, double horizontalPad) {
    final rows = <Widget>[];
    for (var i = 0; i < filtered.length; i += 2) {
      final left = filtered[i];
      final right = i + 1 < filtered.length ? filtered[i + 1] : null;
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildDismissibleCard(context, left)),
            const SizedBox(width: LexivoSpacing.sm),
            Expanded(
              child: right == null
                  ? const SizedBox.shrink()
                  : _buildDismissibleCard(context, right),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        horizontalPad,
        LexivoSpacing.sm,
        horizontalPad,
        96,
      ),
      itemCount: rows.length,
      separatorBuilder: (_, _) => const SizedBox(height: LexivoSpacing.sm),
      itemBuilder: (_, index) => rows[index],
    );
  }

  Widget _buildDismissibleCard(BuildContext context, WordEntry word) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(word.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: LexivoSpacing.lg),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: LexivoRadii.lgAll,
        ),
        child: Icon(
          Icons.delete_outline,
          color: scheme.onErrorContainer,
        ),
      ),
      onDismissed: (_) {
        final originalIndex = widget.service.words.indexOf(word);
        final removed = widget.service.removeWord(word.id);
        if (removed == null) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Removed "${removed.term}".'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () => widget.service.restoreWord(
                  removed,
                  index: originalIndex < 0 ? 0 : originalIndex,
                ),
              ),
            ),
          );
      },
      child: WordCard(
        word: word,
        onTap: () => _openWordDetail(word.id),
        onToggleSaved: () => widget.service.toggleSaved(word.id),
        onToggleMastered: () => widget.service.toggleMastered(word.id),
      ),
    );
  }
}
