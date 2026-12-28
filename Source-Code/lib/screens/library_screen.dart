import 'package:flutter/material.dart';

import '../services/lexicon_service.dart';
import '../widgets/word_card.dart';
import 'word_detail_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.service,
    required this.filter,
    required this.onFilterChanged,
    required this.onAddWord,
  });

  final LexiconService service;
  final LibraryFilter filter;
  final ValueChanged<LibraryFilter> onFilterChanged;
  final VoidCallback onAddWord;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _searchController = TextEditingController();
  String? _selectedPos;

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

  void _clearFilters() {
    _searchController.clear();
    setState(() => _selectedPos = null);
    widget.onFilterChanged(LibraryFilter.all);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final query = _searchController.text;
        final filtered = widget.service.filterWords(
          query: query,
          filter: widget.filter,
          partOfSpeech: _selectedPos,
        );

        final hasActiveFilter = query.trim().isNotEmpty ||
            widget.filter != LibraryFilter.all ||
            _selectedPos != null;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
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
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text('All (${widget.service.totalCount})'),
                    selected: widget.filter == LibraryFilter.all,
                    onSelected: (_) =>
                        widget.onFilterChanged(LibraryFilter.all),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('Saved (${widget.service.savedCount})'),
                    selected: widget.filter == LibraryFilter.saved,
                    onSelected: (_) =>
                        widget.onFilterChanged(LibraryFilter.saved),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('Learning (${widget.service.learningCount})'),
                    selected: widget.filter == LibraryFilter.learning,
                    onSelected: (_) =>
                        widget.onFilterChanged(LibraryFilter.learning),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text('Mastered (${widget.service.masteredCount})'),
                    selected: widget.filter == LibraryFilter.mastered,
                    onSelected: (_) =>
                        widget.onFilterChanged(LibraryFilter.mastered),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                children: [
                  ...LexiconService.partsOfSpeech.map(
                    (pos) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(pos),
                        selected: _selectedPos == pos,
                        onSelected: (selected) => setState(
                          () => _selectedPos = selected ? pos : null,
                        ),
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
            const Divider(height: 1),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 48,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              hasActiveFilter
                                  ? 'No words match your current filters.'
                                  : 'No words in your library yet.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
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
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final word = filtered[index];
                        return Dismissible(
                          key: ValueKey(word.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            padding: const EdgeInsets.only(right: 20),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.errorContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.delete_outline,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onErrorContainer,
                            ),
                          ),
                          onDismissed: (_) {
                            final originalIndex =
                                widget.service.words.indexOf(word);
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
                                      index: originalIndex < 0
                                          ? 0
                                          : originalIndex,
                                    ),
                                  ),
                                ),
                              );
                          },
                          child: WordCard(
                            word: word,
                            onTap: () => _openWordDetail(word.id),
                            onToggleSaved: () =>
                                widget.service.toggleSaved(word.id),
                            onToggleMastered: () =>
                                widget.service.toggleMastered(word.id),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
