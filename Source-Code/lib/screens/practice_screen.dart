import 'dart:math';

import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../theme/lexivo_theme.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/vocabulary_flashcard.dart';
import 'daily_challenge_screen.dart';
import 'fill_in_blanks_screen.dart';
import 'quiz_screen.dart';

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
  List<String> _shuffledOrder = const [];
  int _currentIndex = 0;
  bool _showAnswer = false;
  bool _sessionComplete = false;
  int _sessionReviewed = 0;

  List<WordEntry> get _deck {
    final base = widget.service.filterWords(filter: _deckFilter);
    if (_shuffledOrder.isEmpty) return base;
    final byId = {for (final w in base) w.id: w};
    final ordered = <WordEntry>[];
    for (final id in _shuffledOrder) {
      final word = byId.remove(id);
      if (word != null) ordered.add(word);
    }
    ordered.addAll(byId.values);
    return ordered;
  }

  void _shuffleDeck() {
    final ids = widget.service
        .filterWords(filter: _deckFilter)
        .map((w) => w.id)
        .toList();
    if (ids.length <= 1) return;
    ids.shuffle(Random());
    setState(() {
      _shuffledOrder = ids;
      _currentIndex = 0;
      _showAnswer = false;
      _sessionComplete = false;
    });
  }

  void _selectDeck(LibraryFilter filter) {
    setState(() {
      _deckFilter = filter;
      _shuffledOrder = const [];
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

        return ResponsiveContent(
          maxWidth: LexivoBreakpoints.maxReadingWidth,
          child: Padding(
            padding: const EdgeInsets.all(LexivoSpacing.md),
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
                const SizedBox(height: LexivoSpacing.xs),
                Align(
                  alignment: Alignment.centerRight,
                  child: Wrap(
                    spacing: LexivoSpacing.xs,
                    children: [
                      if (deck.length > 1)
                        TextButton.icon(
                          onPressed: _shuffleDeck,
                          icon: const Icon(Icons.shuffle, size: 18),
                          label: const Text('Shuffle'),
                        ),
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                DailyChallengeScreen(service: widget.service),
                          ),
                        ),
                        icon: const Icon(Icons.emoji_events_outlined, size: 18),
                        label: const Text('Daily Challenge'),
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                FillInBlanksScreen(service: widget.service),
                          ),
                        ),
                        icon: const Icon(Icons.edit_note, size: 18),
                        label: const Text('Fill Blanks'),
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => QuizScreen(service: widget.service),
                          ),
                        ),
                        icon: const Icon(Icons.quiz_outlined, size: 18),
                        label: const Text('Take Quiz'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: LexivoSpacing.xs),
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
                          const SizedBox(height: LexivoSpacing.sm),
                          Text(
                            'No cards in this deck yet.',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: LexivoSpacing.sm),
                          Wrap(
                            spacing: LexivoSpacing.sm,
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
                          padding: const EdgeInsets.all(LexivoSpacing.xl),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(LexivoSpacing.md),
                                decoration: BoxDecoration(
                                  color: context
                                      .lexivoColors.successContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.emoji_events_outlined,
                                  size: 40,
                                  color: context
                                      .lexivoColors.onSuccessContainer,
                                ),
                              ),
                              const SizedBox(height: LexivoSpacing.md),
                              Text(
                                'Session complete!',
                                style: theme.textTheme.headlineSmall,
                              ),
                              const SizedBox(height: LexivoSpacing.xs),
                              Text(
                                'You reviewed $_sessionReviewed '
                                '${_sessionReviewed == 1 ? 'card' : 'cards'} in this session.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: LexivoSpacing.lg),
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
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        'Reviewed: $_sessionReviewed',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: LexivoSpacing.xs),
                  ClipRRect(
                    borderRadius: LexivoRadii.pillAll,
                    child: LinearProgressIndicator(
                      value: (safeIndex + 1) / deck.length,
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: LexivoSpacing.md),
                  Expanded(
                    child: VocabularyFlashcard(
                      word: deck[safeIndex],
                      isFlipped: _showAnswer,
                      onTap: () => setState(() => _showAnswer = !_showAnswer),
                      onSpeak: () =>
                          widget.service.speak(deck[safeIndex].term),
                    ),
                  ),
                  const SizedBox(height: LexivoSpacing.md),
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
                      const SizedBox(width: LexivoSpacing.sm),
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
                  const SizedBox(height: LexivoSpacing.xs),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    runSpacing: LexivoSpacing.xxs,
                    children: [
                      TextButton.icon(
                        onPressed: safeIndex > 0 ? _goPrevious : null,
                        icon: const Icon(Icons.chevron_left),
                        label: const Text('Prev'),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => _showAnswer = !_showAnswer),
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
          ),
        );
      },
    );
  }
}
