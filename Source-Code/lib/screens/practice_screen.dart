import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../services/lexicon_service.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
    required this.service,
    required this.onAddWord,
  });

  final LexiconService service;
  final VoidCallback onAddWord;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  LibraryFilter _deckFilter = LibraryFilter.all;
  int _currentIndex = 0;
  bool _showAnswer = false;
  bool _sessionComplete = false;
  int _sessionReviewed = 0;

  List<WordEntry> get _deck =>
      widget.service.filterWords(filter: _deckFilter);

  void _selectDeck(LibraryFilter filter) {
    setState(() {
      _deckFilter = filter;
      _currentIndex = 0;
      _showAnswer = false;
      _sessionComplete = false;
      _sessionReviewed = 0;
    });
  }

  void _restartSession() {
    setState(() {
      _currentIndex = 0;
      _showAnswer = false;
      _sessionComplete = false;
      _sessionReviewed = 0;
    });
  }

  void _goPrevious() {
    if (_currentIndex <= 0) return;
    setState(() {
      _currentIndex -= 1;
      _showAnswer = false;
      _sessionComplete = false;
    });
  }

  void _goNext(int deckLength) {
    if (_currentIndex + 1 >= deckLength) {
      setState(() => _sessionComplete = true);
      return;
    }
    setState(() {
      _currentIndex += 1;
      _showAnswer = false;
    });
  }

  void _rateCurrent(WordEntry word, int deckLength, {required bool mastered}) {
    widget.service.recordReview(id: word.id, mastered: mastered);
    final updatedDeck = _deck;
    setState(() {
      _sessionReviewed += 1;
      _showAnswer = false;
      if (updatedDeck.isEmpty) {
        _sessionComplete = true;
      } else if (_deckFilter == LibraryFilter.learning && mastered) {
        // Card left the "learning" deck; stay at index unless past the end.
        if (_currentIndex >= updatedDeck.length) {
          _sessionComplete = true;
        }
      } else if (_currentIndex + 1 >= deckLength) {
        _sessionComplete = true;
      } else {
        _currentIndex += 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final deck = _deck;
        final safeIndex =
            deck.isEmpty ? 0 : _currentIndex.clamp(0, deck.length - 1);

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<LibraryFilter>(
                segments: const [
                  ButtonSegment(
                    value: LibraryFilter.all,
                    label: Text('All'),
                  ),
                  ButtonSegment(
                    value: LibraryFilter.learning,
                    label: Text('Learning'),
                  ),
                  ButtonSegment(
                    value: LibraryFilter.saved,
                    label: Text('Saved'),
                  ),
                ],
                selected: {_deckFilter},
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty) {
                    _selectDeck(selection.first);
                  }
                },
              ),
              const SizedBox(height: 16),
              if (deck.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.style_outlined,
                          size: 56,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No cards in this deck yet.',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          children: [
                            if (_deckFilter != LibraryFilter.all)
                              OutlinedButton(
                                onPressed: () =>
                                    _selectDeck(LibraryFilter.all),
                                child: const Text('Switch to All'),
                              ),
                            FilledButton.icon(
                              onPressed: widget.onAddWord,
                              icon: const Icon(Icons.add),
                              label: const Text('Add word'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              else if (_sessionComplete)
                Expanded(
                  child: Center(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.emoji_events_outlined,
                              size: 56,
                              color: scheme.primary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Session complete!',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'You reviewed $_sessionReviewed '
                              '${_sessionReviewed == 1 ? 'card' : 'cards'} in this session.',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            FilledButton.icon(
                              onPressed: _restartSession,
                              icon: const Icon(Icons.replay),
                              label: const Text('Practice Again'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Card ${safeIndex + 1} of ${deck.length}',
                      style: theme.textTheme.labelLarge,
                    ),
                    Text(
                      'Reviewed: $_sessionReviewed',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (safeIndex + 1) / deck.length,
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _buildFlashcard(context, deck[safeIndex]),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _rateCurrent(
                          deck[safeIndex],
                          deck.length,
                          mastered: false,
                        ),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Still Learning'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _rateCurrent(
                          deck[safeIndex],
                          deck.length,
                          mastered: true,
                        ),
                        icon: const Icon(Icons.check),
                        label: const Text('Mastered'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: safeIndex > 0 ? _goPrevious : null,
                      icon: const Icon(Icons.chevron_left),
                      label: const Text('Previous'),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() => _showAnswer = !_showAnswer),
                      icon: const Icon(Icons.flip),
                      label: Text(_showAnswer ? 'Show Word' : 'Show Answer'),
                    ),
                    TextButton.icon(
                      onPressed: () => _goNext(deck.length),
                      label: const Text('Next'),
                      icon: const Icon(Icons.chevron_right),
                      iconAlignment: IconAlignment.end,
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildFlashcard(BuildContext context, WordEntry word) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: _showAnswer ? scheme.secondaryContainer : scheme.primaryContainer,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _showAnswer = !_showAnswer),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: _showAnswer
              ? Center(
                  key: ValueKey('back_${word.id}'),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          word.term,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          word.definition,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: scheme.onSecondaryContainer,
                          ),
                        ),
                        if (word.example.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            '"${word.example}"',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: scheme.onSecondaryContainer
                                  .withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        Text(
                          'Tap card to flip back',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSecondaryContainer
                                .withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Center(
                  key: ValueKey('front_${word.id}'),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Chip(label: Text(word.partOfSpeech)),
                        const SizedBox(height: 12),
                        Text(
                          word.term,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        if (word.phonetic.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            word.phonetic,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: scheme.onPrimaryContainer
                                  .withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        Text(
                          'Tap card to reveal definition',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onPrimaryContainer
                                .withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
