import 'package:flutter/material.dart';

import '../theme/lexivo_spacing.dart';
import '../widgets/onboarding_illustration.dart';

@immutable
class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.illustration,
    required this.highlights,
  });

  final String eyebrow;
  final String title;
  final String description;
  final OnboardingIllustrationKind illustration;
  final List<String> highlights;
}

/// Interactive onboarding flow explaining Lexivo's vocabulary learning features.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onFinish,
  });

  final VoidCallback onFinish;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<_OnboardingSlideData> _slides = [
    _OnboardingSlideData(
      eyebrow: 'DISCOVER',
      title: 'Learn a richer word every day',
      description:
          'Explore curated vocabulary with pronunciation guides, real-world examples, and helpful synonyms.',
      illustration: OnboardingIllustrationKind.discover,
      highlights: ['Word of the Day', 'Phonetics', 'Synonyms'],
    ),
    _OnboardingSlideData(
      eyebrow: 'ORGANIZE',
      title: 'Build your personal lexicon',
      description:
          'Add your own words, search instantaneously, bookmark favorites, and filter by mastery or part of speech.',
      illustration: OnboardingIllustrationKind.organize,
      highlights: ['Instant Search', 'Bookmarks', 'Smart Filters'],
    ),
    _OnboardingSlideData(
      eyebrow: 'PRACTICE',
      title: 'Master faster with flashcards',
      description:
          'Flip interactive cards, mark what you know, and focus practice decks on words you are still learning.',
      illustration: OnboardingIllustrationKind.flashcards,
      highlights: ['Tap to Flip', 'Deck Modes', 'Mastery Tracking'],
    ),
    _OnboardingSlideData(
      eyebrow: 'GROW',
      title: 'Stay consistent, your way',
      description:
          'Set a realistic daily goal, choose light or dark mode, and personalize Lexivo with your favorite accent color.',
      illustration: OnboardingIllustrationKind.progress,
      highlights: ['Daily Goals', 'Light & Dark', 'Custom Accents'],
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;

  bool get _isFirstPage => _currentPage == 0;
  bool get _isLastPage => _currentPage == _slides.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index.clamp(0, _slides.length - 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _next() {
    if (_isLastPage) {
      widget.onFinish();
    } else {
      _goToPage(_currentPage + 1);
    }
  }

  void _previous() {
    if (!_isFirstPage) {
      _goToPage(_currentPage - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: LexivoBreakpoints.maxReadingWidth,
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    LexivoSpacing.md,
                    LexivoSpacing.sm,
                    LexivoSpacing.md,
                    0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_currentPage + 1} / ${_slides.length}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      TextButton(
                        onPressed: widget.onFinish,
                        child: Text(_isLastPage ? 'Done' : 'Skip'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (index) =>
                        setState(() => _currentPage = index),
                    itemBuilder: (context, index) => _OnboardingSlide(
                      data: _slides[index],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    LexivoSpacing.lg,
                    LexivoSpacing.xs,
                    LexivoSpacing.lg,
                    LexivoSpacing.lg,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_slides.length, (index) {
                          final active = index == _currentPage;
                          return Semantics(
                            button: true,
                            label: 'Go to slide ${index + 1}',
                            child: GestureDetector(
                              onTap: () => _goToPage(index),
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: LexivoSpacing.xxs,
                                  vertical: LexivoSpacing.xs,
                                ),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 240),
                                  curve: Curves.easeOutCubic,
                                  height: 8,
                                  width: active ? 26 : 8,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? scheme.primary
                                        : scheme.outlineVariant,
                                    borderRadius: LexivoRadii.pillAll,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: LexivoSpacing.md),
                      Row(
                        children: [
                          if (!_isFirstPage) ...[
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _previous,
                                icon: const Icon(Icons.chevron_left),
                                label: const Text('Back'),
                              ),
                            ),
                            const SizedBox(width: LexivoSpacing.sm),
                          ],
                          Expanded(
                            flex: _isFirstPage ? 1 : 2,
                            child: FilledButton.icon(
                              onPressed: _next,
                              icon: Icon(
                                _isLastPage
                                    ? Icons.check_circle_outline
                                    : Icons.arrow_forward,
                              ),
                              iconAlignment: IconAlignment.end,
                              label: Text(
                                _isLastPage ? 'Get Started' : 'Next',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.data});

  final _OnboardingSlideData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final illustrationSize =
            (constraints.maxHeight * 0.42).clamp(150.0, 260.0);

        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: LexivoSpacing.xl,
              vertical: LexivoSpacing.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                OnboardingIllustration(
                  kind: data.illustration,
                  size: illustrationSize,
                ),
                const SizedBox(height: LexivoSpacing.lg),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: LexivoSpacing.sm,
                    vertical: LexivoSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    borderRadius: LexivoRadii.pillAll,
                  ),
                  child: Text(
                    data.eyebrow,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
                const SizedBox(height: LexivoSpacing.sm),
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: LexivoSpacing.sm),
                Text(
                  data.description,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: LexivoSpacing.md),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: LexivoSpacing.xs,
                  runSpacing: LexivoSpacing.xs,
                  children: data.highlights
                      .map((item) => Chip(label: Text(item)))
                      .toList(growable: false),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
