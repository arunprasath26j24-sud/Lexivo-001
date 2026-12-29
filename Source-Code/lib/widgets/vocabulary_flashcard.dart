import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../theme/lexivo_spacing.dart';
import '../theme/lexivo_theme.dart';

/// Interactive 3D flipping vocabulary flashcard showing the word on the front
/// and its meaning, beginner explanation, example, and synonyms on the back.
class VocabularyFlashcard extends StatefulWidget {
  const VocabularyFlashcard({
    super.key,
    required this.word,
    required this.isFlipped,
    required this.onTap,
    this.onSpeak,
    this.duration = const Duration(milliseconds: 420),
  });

  final WordEntry word;
  final bool isFlipped;
  final VoidCallback onTap;
  final VoidCallback? onSpeak;
  final Duration duration;

  @override
  State<VocabularyFlashcard> createState() => _VocabularyFlashcardState();
}

class _VocabularyFlashcardState extends State<VocabularyFlashcard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
      value: widget.isFlipped ? 1.0 : 0.0,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant VocabularyFlashcard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.word.id != widget.word.id) {
      // Jump cleanly when switching to a new card.
      _controller.value = widget.isFlipped ? 1.0 : 0.0;
    } else if (oldWidget.isFlipped != widget.isFlipped) {
      if (widget.isFlipped) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, _) {
          final angle = _animation.value * math.pi;
          final showBack = angle > math.pi / 2;

          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateY(angle);

          return Transform(
            alignment: Alignment.center,
            transform: transform,
            child: showBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: _BackFace(word: widget.word),
                  )
                : _FrontFace(word: widget.word, onSpeak: widget.onSpeak),
          );
        },
      ),
    );
  }
}

class _FrontFace extends StatelessWidget {
  const _FrontFace({
    required this.word,
    this.onSpeak,
  });

  final WordEntry word;
  final VoidCallback? onSpeak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onPrimaryContainer;

    return Container(
      key: ValueKey('front_${word.id}'),
      decoration: BoxDecoration(
        borderRadius: LexivoRadii.xlAll,
        border: Border.all(color: scheme.outlineVariant),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primaryContainer,
            Color.lerp(scheme.primaryContainer, scheme.surface, 0.28)!,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(LexivoSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                alignment: WrapAlignment.center,
                spacing: LexivoSpacing.xs,
                runSpacing: LexivoSpacing.xxs,
                children: [
                  _Badge(text: word.partOfSpeech, foreground: foreground),
                  _Badge(text: word.category.label, foreground: foreground),
                  _Badge(text: word.difficulty.label, foreground: foreground),
                ],
              ),
              const SizedBox(height: LexivoSpacing.md),
              Text(
                word.term,
                textAlign: TextAlign.center,
                style: theme.textTheme.displaySmall?.copyWith(
                  color: foreground,
                ),
              ),
              if (word.phonetic.isNotEmpty) ...[
                const SizedBox(height: LexivoSpacing.xxs + 2),
                Text(
                  word.phonetic,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w500,
                    color: foreground.withValues(alpha: 0.8),
                  ),
                ),
              ],
              if (onSpeak != null) ...[
                const SizedBox(height: LexivoSpacing.sm),
                IconButton.filledTonal(
                  tooltip: 'Pronounce word',
                  onPressed: onSpeak,
                  icon: const Icon(Icons.volume_up_outlined, size: 20),
                ),
              ],
              const SizedBox(height: LexivoSpacing.xl),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.flip,
                    size: 16,
                    color: foreground.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Tap card to reveal definition',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: foreground.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackFace extends StatelessWidget {
  const _BackFace({required this.word});

  final WordEntry word;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.lexivoColors;
    final foreground = scheme.onSecondaryContainer;

    return Container(
      key: ValueKey('back_${word.id}'),
      decoration: BoxDecoration(
        borderRadius: LexivoRadii.xlAll,
        border: Border.all(color: scheme.secondary.withValues(alpha: 0.35)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.secondaryContainer,
            Color.lerp(scheme.secondaryContainer, scheme.surface, 0.25)!,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.secondary.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(LexivoSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                word.term,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: foreground,
                ),
              ),
              const SizedBox(height: LexivoSpacing.xs),
              Text(
                word.definition,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: foreground,
                ),
              ),
              if (word.simpleExplanation.isNotEmpty) ...[
                const SizedBox(height: LexivoSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(LexivoSpacing.sm),
                  decoration: BoxDecoration(
                    color: semantics.infoContainer.withValues(alpha: 0.8),
                    borderRadius: LexivoRadii.mdAll,
                  ),
                  child: Text(
                    word.simpleExplanation,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: semantics.onInfoContainer,
                    ),
                  ),
                ),
              ],
              if (word.example.isNotEmpty) ...[
                const SizedBox(height: LexivoSpacing.sm),
                Text(
                  '"${word.example}"',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: foreground.withValues(alpha: 0.85),
                  ),
                ),
              ],
              if (word.synonyms.isNotEmpty) ...[
                const SizedBox(height: LexivoSpacing.sm),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: LexivoSpacing.xxs,
                  runSpacing: LexivoSpacing.xxs,
                  children: word.synonyms
                      .take(3)
                      .map(
                        (s) => _Badge(text: s, foreground: foreground),
                      )
                      .toList(growable: false),
                ),
              ],
              const SizedBox(height: LexivoSpacing.lg),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.flip,
                    size: 16,
                    color: foreground.withValues(alpha: 0.7),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Tap card to flip back',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: foreground.withValues(alpha: 0.7),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.text,
    required this.foreground,
  });

  final String text;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: LexivoSpacing.sm,
        vertical: LexivoSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: foreground.withValues(alpha: 0.12),
        borderRadius: LexivoRadii.pillAll,
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
            ),
      ),
    );
  }
}
