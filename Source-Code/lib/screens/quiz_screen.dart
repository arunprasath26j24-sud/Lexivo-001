import 'dart:math';

import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../theme/lexivo_theme.dart';
import '../widgets/responsive_layout.dart';
import 'word_detail_screen.dart';

enum QuizMode {
  wordToMeaning('Word → Meaning'),
  meaningToWord('Meaning → Word');

  const QuizMode(this.label);

  final String label;
}

@immutable
class _QuizQuestion {
  const _QuizQuestion({
    required this.target,
    required this.options,
  });

  final WordEntry target;
  final List<WordEntry> options;
}

/// Interactive multiple-choice vocabulary quiz with 4 options per question,
/// instant right/wrong feedback, streak tracking, and results summary.
class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.service,
    this.questionCount = 5,
    this.deterministic = false,
  });

  final LexiconService service;
  final int questionCount;

  /// When true, avoids randomness for deterministic tests.
  final bool deterministic;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  QuizMode _mode = QuizMode.wordToMeaning;
  List<_QuizQuestion> _questions = const [];
  int _currentIndex = 0;
  int? _selectedOptionIndex;
  int _score = 0;
  int _streak = 0;
  int _bestStreak = 0;
  bool _finished = false;
  final List<WordEntry> _missedWords = [];

  @override
  void initState() {
    super.initState();
    _buildQuiz();
  }

  void _buildQuiz() {
    final allWords = List<WordEntry>.from(widget.service.words);
    if (allWords.length < 4) {
      setState(() {
        _questions = const [];
        _finished = false;
      });
      return;
    }

    final random = widget.deterministic ? Random(42) : Random();
    if (!widget.deterministic) {
      allWords.shuffle(random);
    }

    final count = min(widget.questionCount, allWords.length);
    final generated = <_QuizQuestion>[];

    for (var i = 0; i < count; i++) {
      final target = allWords[i];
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
      generated.add(_QuizQuestion(target: target, options: options));
    }

    setState(() {
      _questions = generated;
      _currentIndex = 0;
      _selectedOptionIndex = null;
      _score = 0;
      _streak = 0;
      _bestStreak = 0;
      _finished = false;
      _missedWords.clear();
    });
  }

  void _selectOption(int index) {
    if (_selectedOptionIndex != null || _finished) return;
    final question = _questions[_currentIndex];
    final chosen = question.options[index];
    final isCorrect = chosen.id == question.target.id;

    setState(() {
      _selectedOptionIndex = index;
      if (isCorrect) {
        _score += 1;
        _streak += 1;
        if (_streak > _bestStreak) _bestStreak = _streak;
      } else {
        _streak = 0;
        _missedWords.add(question.target);
      }
    });

    widget.service.recordReview(id: question.target.id, mastered: isCorrect);
  }

  void _nextQuestion() {
    if (_currentIndex + 1 >= _questions.length) {
      widget.service.recordQuizResult(
        correct: _score,
        total: _questions.length,
      );
      setState(() => _finished = true);
    } else {
      setState(() {
        _currentIndex += 1;
        _selectedOptionIndex = null;
      });
    }
  }

  void _switchMode(QuizMode mode) {
    if (_mode == mode) return;
    _mode = mode;
    _buildQuiz();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary Quiz'),
        actions: [
          if (_questions.isNotEmpty && !_finished)
            Padding(
              padding: const EdgeInsets.only(right: LexivoSpacing.md),
              child: Center(
                child: Chip(
                  avatar: Icon(
                    Icons.local_fire_department,
                    size: 16,
                    color: scheme.primary,
                  ),
                  label: Text('$_streak'),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
        ],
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
                        Icons.quiz_outlined,
                        size: 56,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: LexivoSpacing.sm),
                      Text(
                        'Add at least 4 words to start a quiz.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: LexivoSpacing.md),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Back'),
                      ),
                    ],
                  ),
                ),
              )
            : _finished
                ? _buildResults(context)
                : _buildQuestionView(context),
      ),
    );
  }

  Widget _buildQuestionView(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.lexivoColors;
    final question = _questions[_currentIndex];
    final answered = _selectedOptionIndex != null;
    final isCorrect = answered &&
        question.options[_selectedOptionIndex!].id == question.target.id;

    return ListView(
      padding: const EdgeInsets.all(LexivoSpacing.md),
      children: [
        SegmentedButton<QuizMode>(
          segments: QuizMode.values
              .map(
                (m) => ButtonSegment(
                  value: m,
                  label: Text(m.label),
                ),
              )
              .toList(growable: false),
          selected: {_mode},
          onSelectionChanged: (selection) {
            if (selection.isNotEmpty) _switchMode(selection.first);
          },
        ),
        const SizedBox(height: LexivoSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Question ${_currentIndex + 1} of ${_questions.length}',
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

        // Prompt Card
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
              Text(
                _mode == QuizMode.wordToMeaning
                    ? 'WHAT IS THE MEANING OF'
                    : 'WHICH WORD MATCHES',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onPrimaryContainer.withValues(alpha: 0.78),
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: LexivoSpacing.sm),
              Text(
                _mode == QuizMode.wordToMeaning
                    ? question.target.term
                    : question.target.definition,
                style: _mode == QuizMode.wordToMeaning
                    ? theme.textTheme.displaySmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      )
                    : theme.textTheme.headlineSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
              ),
              if (_mode == QuizMode.wordToMeaning &&
                  question.target.phonetic.isNotEmpty) ...[
                const SizedBox(height: LexivoSpacing.xxs),
                Text(
                  '${question.target.phonetic} · ${question.target.partOfSpeech}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: LexivoSpacing.lg),

        // 4 Option Buttons
        for (var i = 0; i < question.options.length; i++) ...[
          _OptionCard(
            label: String.fromCharCode(65 + i), // A, B, C, D
            text: _mode == QuizMode.wordToMeaning
                ? question.options[i].definition
                : question.options[i].term,
            state: !answered
                ? _OptionState.idle
                : question.options[i].id == question.target.id
                    ? _OptionState.correct
                    : i == _selectedOptionIndex
                        ? _OptionState.wrong
                        : _OptionState.dimmed,
            onTap: answered ? null : () => _selectOption(i),
          ),
          const SizedBox(height: LexivoSpacing.sm),
        ],

        // Instant Feedback Banner
        if (answered) ...[
          const SizedBox(height: LexivoSpacing.xs),
          Container(
            padding: const EdgeInsets.all(LexivoSpacing.md),
            decoration: BoxDecoration(
              color: isCorrect
                  ? semantics.successContainer
                  : scheme.errorContainer,
              borderRadius: LexivoRadii.lgAll,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isCorrect ? Icons.check_circle : Icons.cancel,
                  color: isCorrect
                      ? semantics.onSuccessContainer
                      : scheme.onErrorContainer,
                ),
                const SizedBox(width: LexivoSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCorrect
                            ? 'Correct! Great job.'
                            : 'Not quite — the answer is "${question.target.term}".',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: isCorrect
                              ? semantics.onSuccessContainer
                              : scheme.onErrorContainer,
                        ),
                      ),
                      if (question.target.simpleExplanation.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          question.target.simpleExplanation,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isCorrect
                                ? semantics.onSuccessContainer
                                : scheme.onErrorContainer,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: LexivoSpacing.md),
          FilledButton.icon(
            onPressed: _nextQuestion,
            icon: Icon(
              _currentIndex + 1 >= _questions.length
                  ? Icons.emoji_events_outlined
                  : Icons.arrow_forward,
            ),
            iconAlignment: IconAlignment.end,
            label: Text(
              _currentIndex + 1 >= _questions.length
                  ? 'View Results'
                  : 'Next Question',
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
    final isGreat = percent >= 80;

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
                    color: isGreat
                        ? semantics.successContainer
                        : scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isGreat ? Icons.emoji_events : Icons.school_outlined,
                    size: 44,
                    color: isGreat
                        ? semantics.onSuccessContainer
                        : scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: LexivoSpacing.md),
                Text(
                  isGreat ? 'Outstanding!' : 'Nice effort!',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: LexivoSpacing.xxs),
                Text(
                  'You scored $_score out of $total ($percent%)',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: LexivoSpacing.md),
                ClipRRect(
                  borderRadius: LexivoRadii.pillAll,
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : _score / total,
                    minHeight: 10,
                    color: isGreat ? semantics.success : scheme.primary,
                  ),
                ),
                const SizedBox(height: LexivoSpacing.md),
                Text(
                  'Best streak: $_bestStreak · All-time best: ${widget.service.quizBestScorePercent}%',
                  style: theme.textTheme.bodySmall,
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
                onPressed: _buildQuiz,
                icon: const Icon(Icons.replay),
                label: const Text('Retake Quiz'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

enum _OptionState { idle, correct, wrong, dimmed }

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.label,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String label;
  final String text;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.lexivoColors;

    final (bg, border, badgeBg, badgeFg, trailingIcon) = switch (state) {
      _OptionState.idle => (
          scheme.surface,
          scheme.outlineVariant,
          scheme.surfaceContainerHighest,
          scheme.onSurface,
          null,
        ),
      _OptionState.correct => (
          semantics.successContainer,
          semantics.success,
          semantics.success,
          scheme.onPrimary,
          Icon(Icons.check_circle, color: semantics.success),
        ),
      _OptionState.wrong => (
          scheme.errorContainer,
          scheme.error,
          scheme.error,
          scheme.onError,
          Icon(Icons.cancel, color: scheme.error),
        ),
      _OptionState.dimmed => (
          scheme.surfaceContainerLow,
          scheme.outlineVariant.withValues(alpha: 0.5),
          scheme.surfaceContainerHighest,
          scheme.onSurfaceVariant,
          null,
        ),
    };

    return Opacity(
      opacity: state == _OptionState.dimmed ? 0.6 : 1.0,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: LexivoRadii.lgAll,
          side: BorderSide(
            color: border,
            width: state == _OptionState.correct || state == _OptionState.wrong
                ? 1.8
                : 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(LexivoSpacing.md),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: badgeBg,
                  foregroundColor: badgeFg,
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: badgeFg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: LexivoSpacing.sm),
                Expanded(
                  child: Text(
                    text,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: state == _OptionState.correct
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: LexivoSpacing.xs),
                  trailingIcon,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
