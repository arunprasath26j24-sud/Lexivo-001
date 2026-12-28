import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../theme/lexivo_theme.dart';
import '../widgets/add_word_sheet.dart';
import '../widgets/responsive_layout.dart';
import 'word_detail_screen.dart';

/// Dedicated instant vocabulary search screen with highlighted matches,
/// scope/category filters, relevance vs A–Z sorting, recent search history,
/// quick suggestions, and one-tap add for missing terms.
class SearchScreen extends StatefulWidget {
  const SearchScreen({
    super.key,
    required this.service,
    this.initialQuery = '',
    this.autofocus = true,
  });

  final LexiconService service;
  final String initialQuery;
  final bool autofocus;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _controller;
  final _focusNode = FocusNode();

  LibraryFilter _filter = LibraryFilter.all;
  String? _selectedPos;
  bool _sortAlphabetically = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _applyQuery(String query, {bool saveToHistory = true}) {
    _controller
      ..text = query
      ..selection = TextSelection.collapsed(offset: query.length);
    if (saveToHistory && query.trim().isNotEmpty) {
      widget.service.addRecentSearch(query);
    }
    setState(() {});
  }

  void _clearAll() {
    _controller.clear();
    setState(() {
      _filter = LibraryFilter.all;
      _selectedPos = null;
    });
    _focusNode.requestFocus();
  }

  void _openWordDetail(WordEntry word) {
    final query = _controller.text.trim();
    if (query.isNotEmpty) {
      widget.service.addRecentSearch(query);
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordDetailScreen(
          service: widget.service,
          wordId: word.id,
        ),
      ),
    );
  }

  void _openAddPrefilledWord(String term) {
    AddWordSheet.show(
      context,
      prefilledTerm: term,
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
        widget.service.addWord(
          term: term,
          phonetic: phonetic,
          partOfSpeech: partOfSpeech,
          definition: definition,
          example: example,
          simpleExplanation: simpleExplanation,
          difficulty: difficulty,
          category: category,
          synonyms: synonyms,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added "$term" to Lexivo.')),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: LexivoSpacing.sm),
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            autofocus: widget.autofocus,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                widget.service.addRecentSearch(value);
              }
            },
            decoration: InputDecoration(
              hintText: 'Search words, definitions, examples...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _controller.clear();
                        setState(() {});
                        _focusNode.requestFocus();
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: _sortAlphabetically
                ? 'Sort by relevance'
                : 'Sort alphabetically',
            onPressed: () => setState(
              () => _sortAlphabetically = !_sortAlphabetically,
            ),
            icon: Icon(
              _sortAlphabetically ? Icons.sort_by_alpha : Icons.auto_awesome,
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.service,
        builder: (context, _) {
          final query = _controller.text.trim();
          final hasFilter =
              _filter != LibraryFilter.all || _selectedPos != null;
          final results = widget.service.searchWords(
            query: query,
            filter: _filter,
            partOfSpeech: _selectedPos,
            sortAlphabetically: _sortAlphabetically,
          );

          return ResponsiveContent(
            maxWidth: LexivoBreakpoints.maxReadingWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(
                    LexivoSpacing.md,
                    LexivoSpacing.xs,
                    LexivoSpacing.md,
                    LexivoSpacing.xxs,
                  ),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _filter == LibraryFilter.all,
                        onSelected: (_) =>
                            setState(() => _filter = LibraryFilter.all),
                      ),
                      const SizedBox(width: LexivoSpacing.xs),
                      ChoiceChip(
                        label: const Text('Saved'),
                        selected: _filter == LibraryFilter.saved,
                        onSelected: (_) =>
                            setState(() => _filter = LibraryFilter.saved),
                      ),
                      const SizedBox(width: LexivoSpacing.xs),
                      ChoiceChip(
                        label: const Text('Learning'),
                        selected: _filter == LibraryFilter.learning,
                        onSelected: (_) =>
                            setState(() => _filter = LibraryFilter.learning),
                      ),
                      const SizedBox(width: LexivoSpacing.xs),
                      ChoiceChip(
                        label: const Text('Mastered'),
                        selected: _filter == LibraryFilter.mastered,
                        onSelected: (_) =>
                            setState(() => _filter = LibraryFilter.mastered),
                      ),
                      const SizedBox(width: LexivoSpacing.sm),
                      ...LexiconService.partsOfSpeech.map(
                        (pos) => Padding(
                          padding:
                              const EdgeInsets.only(right: LexivoSpacing.xs),
                          child: FilterChip(
                            label: Text(pos),
                            selected: _selectedPos == pos,
                            onSelected: (selected) => setState(
                              () => _selectedPos = selected ? pos : null,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: query.isEmpty && !hasFilter
                      ? _buildDiscoveryView(context)
                      : _buildResultsView(
                          context,
                          query: query,
                          results: results,
                          hasFilter: hasFilter,
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDiscoveryView(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final recent = widget.service.recentSearches;
    final suggested = widget.service.words.take(6).toList(growable: false);

    return ListView(
      padding: const EdgeInsets.all(LexivoSpacing.md),
      children: [
        if (recent.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'RECENT SEARCHES',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.primary,
                  letterSpacing: 1.0,
                ),
              ),
              TextButton(
                onPressed: widget.service.clearRecentSearches,
                child: const Text('Clear all'),
              ),
            ],
          ),
          const SizedBox(height: LexivoSpacing.xs),
          Wrap(
            spacing: LexivoSpacing.xs,
            runSpacing: LexivoSpacing.xs,
            children: recent.map((term) {
              return InputChip(
                avatar: const Icon(Icons.history, size: 16),
                label: Text(term),
                onPressed: () => _applyQuery(term),
                onDeleted: () => widget.service.removeRecentSearch(term),
              );
            }).toList(growable: false),
          ),
          const SizedBox(height: LexivoSpacing.xl),
        ],
        Text(
          'QUICK SUGGESTIONS',
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.primary,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: LexivoSpacing.xs),
        if (suggested.isEmpty)
          const Text('Add words to your library to see search suggestions.')
        else
          Wrap(
            spacing: LexivoSpacing.xs,
            runSpacing: LexivoSpacing.xs,
            children: suggested.map((word) {
              return ActionChip(
                avatar: const Icon(Icons.trending_up, size: 16),
                label: Text(word.term),
                onPressed: () => _applyQuery(word.term),
              );
            }).toList(growable: false),
          ),
        const SizedBox(height: LexivoSpacing.xl),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(LexivoSpacing.md),
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline, color: scheme.primary),
                const SizedBox(width: LexivoSpacing.sm),
                Expanded(
                  child: Text(
                    'Search matches words, definitions, example sentences, parts of speech, and synonyms instantly.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultsView(
    BuildContext context, {
    required String query,
    required List<WordEntry> results,
    required bool hasFilter,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (results.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(LexivoSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off,
                size: 52,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(height: LexivoSpacing.sm),
              Text(
                query.isNotEmpty
                    ? 'No matches found for "$query".'
                    : 'No words match your selected filters.',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: LexivoSpacing.xs),
              Text(
                'Try a different keyword or add this word directly to your Lexivo library.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: LexivoSpacing.lg),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: LexivoSpacing.sm,
                runSpacing: LexivoSpacing.xs,
                children: [
                  if (query.isNotEmpty)
                    FilledButton.icon(
                      onPressed: () => _openAddPrefilledWord(query),
                      icon: const Icon(Icons.add),
                      label: Text('Add "$query"'),
                    ),
                  if (hasFilter || query.isNotEmpty)
                    OutlinedButton(
                      onPressed: _clearAll,
                      child: const Text('Reset search'),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            LexivoSpacing.md,
            LexivoSpacing.sm,
            LexivoSpacing.md,
            LexivoSpacing.xxs,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${results.length} ${results.length == 1 ? 'result' : 'results'}'
                  '${query.isNotEmpty ? ' for "$query"' : ''}',
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium,
                ),
              ),
              Text(
                _sortAlphabetically ? 'A–Z' : 'Best match',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.primary,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              LexivoSpacing.md,
              LexivoSpacing.xs,
              LexivoSpacing.md,
              LexivoSpacing.xl,
            ),
            itemCount: results.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: LexivoSpacing.xs),
            itemBuilder: (context, index) {
              final word = results[index];
              return _SearchResultCard(
                word: word,
                query: query,
                onTap: () => _openWordDetail(word),
                onToggleSaved: () => widget.service.toggleSaved(word.id),
                onToggleMastered: () => widget.service.toggleMastered(word.id),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({
    required this.word,
    required this.query,
    required this.onTap,
    required this.onToggleSaved,
    required this.onToggleMastered,
  });

  final WordEntry word;
  final String query;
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
            LexivoSpacing.sm,
            LexivoSpacing.xs,
            LexivoSpacing.sm,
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
                            _HighlightedText(
                              text: word.term,
                              query: query,
                              style: theme.textTheme.titleMedium!,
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
                        if (word.phonetic.isNotEmpty)
                          Text(
                            word.phonetic,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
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
              const SizedBox(height: LexivoSpacing.xxs),
              Padding(
                padding: const EdgeInsets.only(right: LexivoSpacing.sm),
                child: _HighlightedText(
                  text: word.definition,
                  query: query,
                  maxLines: 2,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (word.synonyms.isNotEmpty &&
                  query.isNotEmpty &&
                  word.synonyms.any(
                    (s) => s.toLowerCase().contains(query.toLowerCase()),
                  )) ...[
                const SizedBox(height: LexivoSpacing.xs),
                Wrap(
                  spacing: LexivoSpacing.xxs,
                  runSpacing: LexivoSpacing.xxs,
                  children: word.synonyms
                      .where(
                        (s) => s.toLowerCase().contains(query.toLowerCase()),
                      )
                      .map(
                        (s) => Chip(
                          label: Text('syn: $s'),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(growable: false),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HighlightedText extends StatelessWidget {
  const _HighlightedText({
    required this.text,
    required this.query,
    required this.style,
    this.maxLines,
  });

  final String text;
  final String query;
  final TextStyle style;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return Text(
        text,
        style: style,
        maxLines: maxLines,
        overflow: maxLines != null ? TextOverflow.ellipsis : null,
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final lowerText = text.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;

    while (start < text.length) {
      final index = lowerText.indexOf(normalizedQuery, start);
      if (index == -1) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }
      spans.add(
        TextSpan(
          text: text.substring(index, index + normalizedQuery.length),
          style: style.copyWith(
            color: scheme.onPrimaryContainer,
            backgroundColor: scheme.primaryContainer,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
      start = index + normalizedQuery.length;
    }

    return RichText(
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : TextOverflow.clip,
      text: TextSpan(style: style, children: spans),
    );
  }
}
