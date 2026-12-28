import 'dart:math';

import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../theme/lexivo_theme.dart';
import '../widgets/responsive_layout.dart';
import 'word_detail_screen.dart';

@immutable
class _BlankQuestion {
  const _BlankQuestion({
    required this.target,
    required this.maskedSentence,
    required this.fullSentence,
    required this.explanation,
    required this.options,
  });

  final WordEntry target;
  final String maskedSentence;
  final String fullSentence;
  final String explanation;
  final List<WordEntry> options;
}

/// Interactive fill-in-the-blanks activity where learners pick the right
/// vocabulary word to complete a real example sentence.
class FillInBlanksScreen extends StatefulWidget {
  const FillInBlanksScreen({
    super.key,
    required this.service,
    this.questionCount = 5,
    this.deterministic = false,
  });

  final LexiconService service;
  final int questionCount;
  final bool deterministic;

  @override
  State<FillInBlanksScreen> createState() => _FillInBlanksScreenState();
}

class _FillInBlanksScreenState extends State<FillInBlanksScreen> {
  static const String _blankToken = '______';

  List<_BlankQuestion> _questions = const [];
  int _currentIndex = 0;
  int? _selectedOptionIndex;
  bool _showHint = false;
  int _score = 0;
  bool _finished = false;
  final List<WordEntry> _missedWords = [];

  @override
  void initState() {
    super.initState();
    _buildSession();
  }

  String _maskTerm(String sentence, String term) {
    final trimmed = term.trim();
    if (trimmed.isEmpty) return sentence;
    final exact = RegExp(
      r'\b' + RegExp.escape(trimmed) + r'[a-z]*\b',
      caseSensitive: false,
    );
    if (exact.hasMatch(sentence)) {
      return sentence.replaceFirst(exact, _blankToken);
    }
    if (trimmed.length >= 5) {
      final stem = trimmed.substring(0, trimmed.length - 1);
      final stemRegex = RegExp(
        r'\b' + RegExp.escape(stem) + r'[a-z]*\b',
        caseSensitive: false,
      );
      if (stemRegex.hasMatch(sentence)) {
        return sentence.replaceFirst(stemRegex, _blankToken);
      }
    }
    return 'A word that means "${sentence.toLowerCase()}" is $_blankToken.';
  }

  void _buildSession() {
    final allWords = List<WordEntry>.from(widget.service.words);
    if (allWords.length < 4) {
      setState(() {
        _questions = const [];
        _finished = false;
      });
      return;
    }

    final random = widget.deterministic ? Random(7) : Random();
    if (!widget.deterministic) {
      allWords.shuffle(random);
    }

    final count = min(widget.questionCount, allWords.length);
    final generated = <_BlankQuestion>[];

    for (var i = 0; i < count; i++) {
      final target = allWords[i];
      final examples = target.allExamples;
      final chosenExample = examples.isNotEmpty
          ? examples[widget.deterministic ? 0 : random.nextInt(examples.length)]
          : WordExample(
              sentence: target.definition,
              explanation: target.simpleExplanation,
            );

      final masked = _maskTerm(chosenExample.sentence, target.term);
      final distractors = widget.service.words
          .where((w) => w.id != target.id)
          .toList();
      if (!widget.deterministic) {
        distractors.shuffle(random);
      }
      final options = <WordEntry>[target, ...distractors.take(3)];
      if (!widget.deterministic) {
        options.shuffle(random);
      }

      generated.add(
        _BlankQuestion(
          target: target,
          maskedSentence: masked,
          fullSentence: chosenExample.sentence,
          explanation: chosenExample.explanation.isNotEmpty
              ? chosenExample.explanation
              : target.simpleExplanation,
          options: options,
        ),
      );
    }

    setState(() {
      _questions = generated;
      _currentIndex = 0;
      _selectedOptionIndex = null;
      _showHint = false;
      _score = 0;
      _finished = false;
      _missedWords.clear();
    });
  }

  void _pickWord(int index) {
    if (_selectedOptionIndex != null || _finished) return;
    final question = _questions[_currentIndex];
    final isCorrect = question.options[index].id == question.target.id;

    setState(() {
      _selectedOptionIndex = index;
      if (isCorrect) {
        _score += 1;
      } else {
        _missedWords.add(question.target);
      }
    });

    widget.service.recordReview(id: question.target.id, mastered: isCorrect);
  }

  void _next() {
    if (_currentIndex + 1 >= _questions.length) {
      widget.service.recordFillBlanksResult(
        correct: _score,
        total: _questions.length,
      );
      setState(() => _finished = true);
    } else {
      setState(() {
        _currentIndex += 1;
        _selectedOptionIndex = null;
        _showHint = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fill in the Blanks'),
      ),
      body: ResponsiveContent(
        maxWidth: LexivoBreakpoints.maxReadingWidth,
        child: _questions.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(LexivoSpacing.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_note,
                        size: 56,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: LexivoSpacing.sm),
                      Text(
                        'Add at least 4 words to play Fill in the Blanks.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              )
            : _finished
                ? _buildResults(context)
                : _buildActivity(context),
      ),
    );
  }

  Widget _buildActivity(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.lexivoColors;
    final question = _questions[_currentIndex];
    final answered = _selectedOptionIndex != null;
    final isCorrect = answered &&
        question.options[_selectedOptionIndex!].id == question.target.id;

    final filledText = answered
        ? question.options[_selectedOptionIndex!].term
        : _blankToken;

    final parts = question.maskedSentence.split(_blankToken);

    return ListView(
      padding: const EdgeInsets.all(LexivoSpacing.md),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Sentence ${_currentIndex + 1} of ${_questions.length}',
              style: theme.textTheme.labelLarge?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              'Score: $_score',
              style: theme.textTheme.labelLarge?.copyWith(
                color: scheme.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: LexivoSpacing.xs),
        ClipRRect(
          borderRadius: LexivoRadii.pillAll,
          child: LinearProgressIndicator(
            value: (_currentIndex + (answered ? 1 : 0)) / _questions.length,
            minHeight: 7,
          ),
        ),
        const SizedBox(height: LexivoSpacing.lg),

        // Sentence Card with inline blank / chosen word highlight
        Card(
          color: scheme.primaryContainer.withValues(alpha: 0.45),
          child: Padding(
            padding: const EdgeInsets.all(LexivoSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'COMPLETE THE SENTENCE',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: LexivoSpacing.md),
                RichText(
                  text: TextSpan(
                    style: theme.textTheme.headlineSmall?.copyWith(
                      height: 1.45,
                      color: scheme.onSurface,
                    ),
                    children: [
                      if (parts.isNotEmpty) TextSpan(text: parts.first),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: !answered
                                ? scheme.surface
                                : isCorrect
                                    ? semantics.successContainer
                                    : scheme.errorContainer,
                            borderRadius: LexivoRadii.smAll,
                            border: Border.all(
                              color: !answered
                                  ? scheme.primary
                                  : isCorrect
                                      ? semantics.success
                                      : scheme.error,
                              width: 1.6,
                            ),
                          ),
                          child: Text(
                            filledText,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: !answered
                                  ? scheme.primary
                                  : isCorrect
                                      ? semantics.onSuccessContainer
                                      : scheme.onErrorContainer,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      if (parts.length > 1)
                        TextSpan(text: parts.sublist(1).join(_blankToken)),
                    ],
                  ),
                ),
                if (!answered) ...[
                  const SizedBox(height: LexivoSpacing.md),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => setState(() => _showHint = !_showHint),
                      icon: const Icon(Icons.lightbulb_outline, size: 18),
                      label: Text(_showHint ? 'Hide hint' : 'Show hint'),
                    ),
                  ),
                  if (_showHint)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: LexivoSpacing.xs),
                      padding: const EdgeInsets.all(LexivoSpacing.sm),
                      decoration: BoxDecoration(
                        color: semantics.infoContainer,
                        borderRadius: LexivoRadii.mdAll,
                      ),
                      child: Text(
                        'Hint: ${question.target.partOfSpeech} · Starts with "${question.target.term[0].toUpperCase()}" · ${question.target.definition}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: semantics.onInfoContainer,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: LexivoSpacing.lg),

        Text(
          'CHOOSE THE BEST WORD',
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.primary,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: LexivoSpacing.sm),

        // Word Bank Options
        Wrap(
          spacing: LexivoSpacing.sm,
          runSpacing: LexivoSpacing.sm,
          children: List.generate(question.options.length, (i) {
            final option = question.options[i];
            final isTarget = option.id == question.target.id;
            final isChosen = i == _selectedOptionIndex;

            final Color bg = !answered
                ? scheme.surface
                : isTarget
                    ? semantics.successContainer
                    : isChosen
                        ? scheme.errorContainer
                        : scheme.surfaceContainerLow;
            final Color border = !answered
                ? scheme.outlineVariant
                : isTarget
                    ? semantics.success
                    : isChosen
                        ? scheme.error
                        : scheme.outlineVariant.withValues(alpha: 0.4);
            final Color fg = !answered
                ? scheme.onSurface
                : isTarget
                    ? semantics.onSuccessContainer
                    : isChosen
                        ? scheme.onErrorContainer
                        : scheme.onSurfaceVariant;

            return OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: bg,
                foregroundColor: fg,
                side: BorderSide(
                  color: border,
                  width: answered && (isTarget || isChosen) ? 1.8 : 1.0,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: LexivoSpacing.md,
                  vertical: LexivoSpacing.sm,
                ),
              ),
              onPressed: answered ? null : () => _pickWord(i),
              icon: answered && isTarget
                  ? Icon(Icons.check_circle, size: 18, color: semantics.success)
                  : answered && isChosen
                      ? Icon(Icons.cancel, size: 18, color: scheme.error)
                      : const Icon(Icons.text_fields, size: 18),
              label: Text(option.term),
            );
          }),
        ),

        if (answered) ...[
          const SizedBox(height: LexivoSpacing.lg),
          Container(
            padding: const EdgeInsets.all(LexivoSpacing.md),
            decoration: BoxDecoration(
              color: isCorrect
                  ? semantics.successContainer
                  : scheme.errorContainer,
              borderRadius: LexivoRadii.lgAll,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCorrect
                      ? 'Spot on! "${question.target.term}" fits perfectly.'
                      : 'The correct word is "${question.target.term}".',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: isCorrect
                        ? semantics.onSuccessContainer
                        : scheme.onErrorContainer,
                  ),
                ),
                if (question.explanation.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    question.explanation,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isCorrect
                          ? semantics.onSuccessContainer
                          : scheme.onErrorContainer,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  'Full sentence: "${question.fullSentence}"',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: isCorrect
                        ? semantics.onSuccessContainer
                        : scheme.onErrorContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: LexivoSpacing.md),
          FilledButton.icon(
            onPressed: _next,
            icon: Icon(
              _currentIndex + 1 >= _questions.length
                  ? Icons.emoji_events_outlined
                  : Icons.arrow_forward,
            ),
            iconAlignment: IconAlignment.end,
            label: Text(
              _currentIndex + 1 >= _questions.length
                  ? 'View Summary'
                  : 'Next Sentence',
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildResults(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.lexivoColors;
    final total = _questions.length;
    final percent = total == 0 ? 0 : ((_score / total) * 100).round();

    return ListView(
      padding: const EdgeInsets.all(LexivoSpacing.lg),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(LexivoSpacing.xl),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(LexivoSpacing.md),
                  decoration: BoxDecoration(
                    color: percent >= 80
                        ? semantics.successContainer
                        : scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    percent >= 80 ? Icons.emoji_events : Icons.edit_note,
                    size: 42,
                    color: percent >= 80
                        ? semantics.onSuccessContainer
                        : scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: LexivoSpacing.md),
                Text(
                  percent >= 80 ? 'Great usage!' : 'Keep practicing!',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: LexivoSpacing.xxs),
                Text(
                  'You completed $_score of $total sentences ($percent%)',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_missedWords.isNotEmpty) ...[
          const SizedBox(height: LexivoSpacing.lg),
          Text(
            'WORDS TO REVIEW',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.primary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: LexivoSpacing.xs),
          for (final word in _missedWords) ...[
            Card(
              child: ListTile(
                title: Text(word.term),
                subtitle: Text(
                  word.definition,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => WordDetailScreen(
                      service: widget.service,
                      wordId: word.id,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: LexivoSpacing.xs),
          ],
        ],
        const SizedBox(height: LexivoSpacing.lg),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Done'),
              ),
            ),
            const SizedBox(width: LexivoSpacing.sm),
            Expanded(
              child: FilledButton.icon(
                onPressed: _buildSession,
                icon: const Icon(Icons.replay),
                label: const Text('Play Again'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
