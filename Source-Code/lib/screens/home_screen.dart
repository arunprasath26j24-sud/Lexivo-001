import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../services/auth_service.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../theme/lexivo_theme.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/stat_card.dart';
import '../widgets/state_views.dart';
import '../widgets/word_card.dart';
import 'daily_challenge_screen.dart';
import 'fill_in_blanks_screen.dart';
import 'learning_progress_screen.dart';
import 'profile_screen.dart';
import 'quiz_screen.dart';
import 'search_screen.dart';
import 'word_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.service,
    required this.authService,
    required this.onOpenLibrary,
    required this.onOpenPractice,
    required this.onOpenSettings,
    required this.onAddWord,
  });

  final LexiconService service;
  final AuthService authService;
  final void Function({
    LibraryFilter filter,
    String? partOfSpeech,
    LexivoCategory? category,
    String query,
  }) onOpenLibrary;
  final VoidCallback onOpenPractice;
  final VoidCallback onOpenSettings;
  final VoidCallback onAddWord;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openWordDetail(BuildContext context, String wordId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WordDetailScreen(
          service: widget.service,
          wordId: wordId,
        ),
      ),
    );
  }

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _firstName() {
    final name = widget.authService.currentUser?.displayName.trim() ?? '';
    if (name.isEmpty) return 'Learner';
    return name.split(RegExp(r'\s+')).first;
  }

  void _submitSearch() {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;
    widget.onOpenLibrary(
      filter: LibraryFilter.all,
      partOfSpeech: null,
      query: query,
    );
  }

  IconData _categoryIcon(LexivoCategory category) => switch (category) {
        LexivoCategory.dailyLife => Icons.wb_sunny_outlined,
        LexivoCategory.education => Icons.school_outlined,
        LexivoCategory.business => Icons.business_center_outlined,
        LexivoCategory.technology => Icons.memory_outlined,
        LexivoCategory.communication => Icons.forum_outlined,
      };

  Color _categoryColor(BuildContext context, LexivoCategory category) {
    final scheme = Theme.of(context).colorScheme;
    final semantics = context.lexivoColors;
    return switch (category) {
      LexivoCategory.dailyLife => semantics.warning,
      LexivoCategory.education => semantics.info,
      LexivoCategory.business => scheme.primary,
      LexivoCategory.technology => semantics.success,
      LexivoCategory.communication => scheme.tertiary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.lexivoColors;

    return ListenableBuilder(
      listenable: Listenable.merge([widget.service, widget.authService]),
      builder: (context, _) {
        final service = widget.service;
        final featured = service.wordOfTheDay;
        final user = widget.authService.currentUser;
        final query = _searchController.text.trim();
        final searchMatches = query.isEmpty
            ? const <WordEntry>[]
            : service.filterWords(query: query).take(4).toList(growable: false);
        final recentWords = service.words.take(4).toList(growable: false);
        final masteryPercent = (service.masteryRate * 100).round();

        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= LexivoBreakpoints.medium;
            final padding =
                isWide ? LexivoSpacing.pageWide : LexivoSpacing.pageCompact;

            return ResponsiveContent(
              child: ListView(
                padding: padding,
                children: [
                  // 1. Greeting Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_greetingText()}, ${_firstName()}',
                              style: theme.textTheme.headlineSmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Ready to expand your vocabulary today?',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: LexivoSpacing.sm),
                      Tooltip(
                        message: 'Open profile',
                        child: InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => ProfileScreen(
                                service: widget.service,
                                authService: widget.authService,
                                onOpenPractice: widget.onOpenPractice,
                              ),
                            ),
                          ),
                          customBorder: const CircleBorder(),
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: scheme.primaryContainer,
                            foregroundColor: scheme.onPrimaryContainer,
                            child: Text(
                              user?.initials ?? 'L',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: LexivoSpacing.md),

                  // 2. Search Bar (with inline instant matches)
                  TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _submitSearch(),
                    decoration: InputDecoration(
                      hintText: 'Search vocabulary, meanings, or synonyms',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: query.isEmpty
                          ? null
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Clear search',
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.close),
                                ),
                                IconButton(
                                  tooltip: 'Open in Library',
                                  onPressed: _submitSearch,
                                  icon: const Icon(Icons.arrow_forward),
                                ),
                              ],
                            ),
                    ),
                  ),
                  if (query.isNotEmpty) ...[
                    const SizedBox(height: LexivoSpacing.xs),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(LexivoSpacing.sm),
                        child: searchMatches.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(LexivoSpacing.xs),
                                child: Text(
                                  'No words match "$query".',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final match in searchMatches)
                                    ListTile(
                                      dense: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: LexivoSpacing.xs,
                                      ),
                                      title: Text(match.term),
                                      subtitle: Text(
                                        match.definition,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      trailing: Chip(
                                        label: Text(match.partOfSpeech),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                      onTap: () =>
                                          _openWordDetail(context, match.id),
                                    ),
                                  Wrap(
                                    alignment: WrapAlignment.end,
                                    spacing: LexivoSpacing.xs,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () => Navigator.of(context).push(
                                          MaterialPageRoute<void>(
                                            builder: (_) => SearchScreen(
                                              service: widget.service,
                                              initialQuery: query,
                                            ),
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.manage_search,
                                          size: 16,
                                        ),
                                        label: const Text('Full search'),
                                      ),
                                      TextButton.icon(
                                        onPressed: _submitSearch,
                                        icon: const Icon(
                                          Icons.open_in_new,
                                          size: 16,
                                        ),
                                        label: const Text('See all in Library'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                  const SizedBox(height: LexivoSpacing.md),

                  // 3. Daily Word Hero Card
                  if (featured != null) ...[
                    LexivoFadeIn(
                      child: _HeroWordCard(
                        word: featured,
                        onTap: () => _openWordDetail(context, featured.id),
                        onToggleSaved: () => service.toggleSaved(featured.id),
                        onNextWord: service.totalCount > 1
                            ? service.cycleDailyWord
                            : null,
                      ),
                    ),
                    const SizedBox(height: LexivoSpacing.md),
                  ],

                  // 3b. Daily Vocabulary Challenge Banner
                  if (service.dailyChallengeTotalCount > 0) ...[
                    _DailyChallengeBanner(
                      completed: service.dailyChallengeCompletedCount,
                      total: service.dailyChallengeTotalCount,
                      progress: service.dailyChallengeProgress,
                      isComplete: service.isDailyChallengeComplete,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              DailyChallengeScreen(service: service),
                        ),
                      ),
                    ),
                    const SizedBox(height: LexivoSpacing.lg),
                  ],

                  // 4. Categories
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Categories',
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      TextButton(
                        onPressed: () => widget.onOpenLibrary(
                          filter: LibraryFilter.all,
                          partOfSpeech: null,
                          query: '',
                        ),
                        child: const Text('Browse all'),
                      ),
                    ],
                  ),
                  const SizedBox(height: LexivoSpacing.xs),
                  SizedBox(
                    height: 102,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: LexivoCategory.values.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: LexivoSpacing.sm),
                      itemBuilder: (context, index) {
                        final category = LexivoCategory.values[index];
                        final count = service.countByCategory(category);
                        return _CategoryTile(
                          label: category.label,
                          count: count,
                          icon: _categoryIcon(category),
                          accentColor: _categoryColor(context, category),
                          onTap: () => widget.onOpenLibrary(
                            filter: LibraryFilter.all,
                            category: category,
                            query: '',
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: LexivoSpacing.lg),

                  // 5. Learning Statistics
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Learning statistics',
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LearningProgressScreen(
                              service: service,
                              onOpenPractice: widget.onOpenPractice,
                            ),
                          ),
                        ),
                        label: const Text('View progress'),
                        icon: const Icon(Icons.chevron_right, size: 18),
                        iconAlignment: IconAlignment.end,
                      ),
                    ],
                  ),
                  const SizedBox(height: LexivoSpacing.xs),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(LexivoSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.track_changes,
                                      size: 18,
                                      color: scheme.primary,
                                    ),
                                    const SizedBox(width: LexivoSpacing.xs),
                                    Flexible(
                                      child: Text(
                                        'Daily goal',
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleSmall,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: LexivoSpacing.xs),
                              Text(
                                '${service.reviewedToday}/${service.settings.dailyGoal} reviewed',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.primary,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: LexivoSpacing.xs),
                          ClipRRect(
                            borderRadius: LexivoRadii.pillAll,
                            child: LinearProgressIndicator(
                              value: service.dailyProgress,
                              minHeight: 8,
                            ),
                          ),
                          const SizedBox(height: LexivoSpacing.md),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.insights,
                                      size: 18,
                                      color: semantics.success,
                                    ),
                                    const SizedBox(width: LexivoSpacing.xs),
                                    Flexible(
                                      child: Text(
                                        'Overall mastery',
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleSmall,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '$masteryPercent%',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: semantics.success,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: LexivoSpacing.xs),
                          ClipRRect(
                            borderRadius: LexivoRadii.pillAll,
                            child: LinearProgressIndicator(
                              value: service.masteryRate,
                              color: semantics.success,
                              minHeight: 8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: LexivoSpacing.sm),
                  Row(
                    children: [
                      Expanded(
                        child: StatCard(
                          label: 'Total words',
                          value: '${service.totalCount}',
                          icon: Icons.library_books_outlined,
                          onTap: () => widget.onOpenLibrary(
                            filter: LibraryFilter.all,
                            partOfSpeech: null,
                            query: '',
                          ),
                        ),
                      ),
                      const SizedBox(width: LexivoSpacing.sm),
                      Expanded(
                        child: StatCard(
                          label: 'Saved',
                          value: '${service.savedCount}',
                          icon: Icons.bookmark_outline,
                          accentColor: semantics.warning,
                          onTap: () => widget.onOpenLibrary(
                            filter: LibraryFilter.saved,
                            partOfSpeech: null,
                            query: '',
                          ),
                        ),
                      ),
                      const SizedBox(width: LexivoSpacing.sm),
                      Expanded(
                        child: StatCard(
                          label: 'Mastered',
                          value: '${service.masteredCount}',
                          icon: Icons.check_circle_outline,
                          accentColor: semantics.success,
                          onTap: () => widget.onOpenLibrary(
                            filter: LibraryFilter.mastered,
                            partOfSpeech: null,
                            query: '',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: LexivoSpacing.md),
                  Wrap(
                    spacing: LexivoSpacing.sm,
                    runSpacing: LexivoSpacing.xs,
                    children: [
                      FilledButton.icon(
                        onPressed: widget.onOpenPractice,
                        icon: const Icon(Icons.style_outlined),
                        label: const Text('Practice Flashcards'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => QuizScreen(service: service),
                          ),
                        ),
                        icon: const Icon(Icons.quiz_outlined),
                        label: const Text('Take Quiz'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                FillInBlanksScreen(service: service),
                          ),
                        ),
                        icon: const Icon(Icons.edit_note),
                        label: const Text('Fill Blanks'),
                      ),
                      OutlinedButton.icon(
                        onPressed: widget.onAddWord,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Word'),
                      ),
                    ],
                  ),
                  const SizedBox(height: LexivoSpacing.xl),

                  // 6. Recent Vocabulary
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Recent vocabulary',
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: LexivoSpacing.xs),
                      TextButton.icon(
                        onPressed: () => widget.onOpenLibrary(
                          filter: LibraryFilter.all,
                          partOfSpeech: null,
                          query: '',
                        ),
                        label: const Text('View all'),
                        icon: const Icon(Icons.chevron_right, size: 18),
                        iconAlignment: IconAlignment.end,
                      ),
                    ],
                  ),
                  const SizedBox(height: LexivoSpacing.xs),
                  if (recentWords.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(LexivoSpacing.lg),
                        child: Column(
                          children: [
                            const Text('Your lexicon is empty.'),
                            const SizedBox(height: LexivoSpacing.xs),
                            TextButton.icon(
                              onPressed: widget.onAddWord,
                              icon: const Icon(Icons.add),
                              label: const Text('Add your first word'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (isWide)
                    _buildTwoColumnGrid(context, recentWords)
                  else
                    Column(
                      children: [
                        for (final word in recentWords) ...[
                          WordCard(
                            word: word,
                            onTap: () => _openWordDetail(context, word.id),
                            onToggleSaved: () => service.toggleSaved(word.id),
                            onToggleMastered: () =>
                                service.toggleMastered(word.id),
                          ),
                          const SizedBox(height: LexivoSpacing.xs),
                        ],
                      ],
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTwoColumnGrid(BuildContext context, List<WordEntry> words) {
    final rows = <Widget>[];
    for (var i = 0; i < words.length; i += 2) {
      final left = words[i];
      final right = i + 1 < words.length ? words[i + 1] : null;
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: WordCard(
                word: left,
                onTap: () => _openWordDetail(context, left.id),
                onToggleSaved: () => widget.service.toggleSaved(left.id),
                onToggleMastered: () => widget.service.toggleMastered(left.id),
              ),
            ),
            const SizedBox(width: LexivoSpacing.sm),
            Expanded(
              child: right == null
                  ? const SizedBox.shrink()
                  : WordCard(
                      word: right,
                      onTap: () => _openWordDetail(context, right.id),
                      onToggleSaved: () => widget.service.toggleSaved(right.id),
                      onToggleMastered: () =>
                          widget.service.toggleMastered(right.id),
                    ),
            ),
          ],
        ),
      );
      if (i + 2 < words.length) {
        rows.add(const SizedBox(height: LexivoSpacing.sm));
      }
    }
    return Column(children: rows);
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.count,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 146,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(LexivoSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.14),
                        borderRadius: LexivoRadii.smAll,
                      ),
                      child: Icon(icon, size: 18, color: accentColor),
                    ),
                    Text(
                      '$count ${count == 1 ? 'word' : 'words'}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: accentColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroWordCard extends StatelessWidget {
  const _HeroWordCard({
    required this.word,
    required this.onTap,
    required this.onToggleSaved,
    this.onNextWord,
  });

  final WordEntry word;
  final VoidCallback onTap;
  final VoidCallback onToggleSaved;
  final VoidCallback? onNextWord;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = scheme.onPrimary;

    return Container(
      decoration: BoxDecoration(
        borderRadius: LexivoRadii.xlAll,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primary,
            Color.lerp(scheme.primary, scheme.tertiary, 0.35) ?? scheme.primary,
          ],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(LexivoSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: LexivoSpacing.sm,
                        vertical: LexivoSpacing.xxs,
                      ),
                      decoration: BoxDecoration(
                        color: foreground.withValues(alpha: 0.16),
                        borderRadius: LexivoRadii.pillAll,
                      ),
                      child: Text(
                        'WORD OF THE DAY',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: foreground,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (onNextWord != null)
                          IconButton(
                            tooltip: 'Next daily word',
                            onPressed: onNextWord,
                            icon: Icon(Icons.shuffle, color: foreground),
                          ),
                        IconButton(
                          tooltip: word.isSaved
                              ? 'Remove bookmark'
                              : 'Bookmark word',
                          onPressed: onToggleSaved,
                          icon: Icon(
                            word.isSaved
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                            color: foreground,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: LexivoSpacing.xs),
                Text(
                  word.term,
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: foreground,
                  ),
                ),
                if (word.phonetic.isNotEmpty) ...[
                  const SizedBox(height: LexivoSpacing.xxs),
                  Text(
                    '${word.phonetic} · ${word.partOfSpeech}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: foreground.withValues(alpha: 0.88),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
                const SizedBox(height: LexivoSpacing.sm),
                Text(
                  word.definition,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: foreground.withValues(alpha: 0.95),
                  ),
                ),
                const SizedBox(height: LexivoSpacing.lg),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: foreground,
                    foregroundColor: scheme.primary,
                    elevation: 0,
                  ),
                  onPressed: onTap,
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: const Text('Explore word'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyChallengeBanner extends StatelessWidget {
  const _DailyChallengeBanner({
    required this.completed,
    required this.total,
    required this.progress,
    required this.isComplete,
    required this.onTap,
  });

  final int completed;
  final int total;
  final double progress;
  final bool isComplete;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantics = context.lexivoColors;
    final accent = isComplete ? semantics.success : scheme.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(LexivoSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: LexivoRadii.smAll,
                    ),
                    child: Icon(
                      isComplete
                          ? Icons.emoji_events
                          : Icons.emoji_events_outlined,
                      size: 20,
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: LexivoSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily Vocabulary Challenge',
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          isComplete
                              ? 'Completed all $total words today!'
                              : '$completed of $total new words completed',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: LexivoSpacing.xs),
                  FilledButton.tonal(
                    onPressed: onTap,
                    child: Text(isComplete ? 'Review' : 'Start'),
                  ),
                ],
              ),
              const SizedBox(height: LexivoSpacing.sm),
              ClipRRect(
                borderRadius: LexivoRadii.pillAll,
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  color: accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
