import 'package:flutter/material.dart';

import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';
import '../theme/lexivo_theme.dart';
import '../widgets/responsive_layout.dart';
import 'daily_challenge_screen.dart';
import 'fill_in_blanks_screen.dart';
import 'quiz_screen.dart';
import 'word_detail_screen.dart';

/// Learning History screen showing previously studied words and completed
/// activities with search, type filters, revisit navigation, and clear controls.
class LearningHistoryScreen extends StatefulWidget {
  const LearningHistoryScreen({
    super.key,
    required this.service,
  });

  final LexiconService service;

  @override
  State<LearningHistoryScreen> createState() => _LearningHistoryScreenState();
}

class _LearningHistoryScreenState extends State<LearningHistoryScreen> {
  final _searchController = TextEditingController();
  LearningActivityType? _selectedType;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatTimestamp(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    final month = time.month.toString().padLeft(2, '0');
    final day = time.day.toString().padLeft(2, '0');
    return '${time.year}-$month-$day · $hour:$minute';
  }

  (IconData, Color) _styleForType(
    BuildContext context,
    LearningActivityType type,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final semantics = context.lexivoColors;
    return switch (type) {
      LearningActivityType.wordStudied => (Icons.menu_book_outlined, semantics.info),
      LearningActivityType.flashcardReviewed => (Icons.style_outlined, scheme.primary),
      LearningActivityType.quizCompleted => (Icons.quiz_outlined, semantics.success),
      LearningActivityType.fillBlanksCompleted => (Icons.edit_note, semantics.warning),
      LearningActivityType.challengeCompleted => (Icons.emoji_events_outlined, scheme.tertiary),
    };
  }

  void _revisitEntry(LearningHistoryEntry entry) {
    if (entry.wordId != null && widget.service.findById(entry.wordId!) != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => WordDetailScreen(
            service: widget.service,
            wordId: entry.wordId!,
          ),
        ),
      );
      return;
    }

    final Widget screen = switch (entry.type) {
      LearningActivityType.quizCompleted => QuizScreen(service: widget.service),
      LearningActivityType.fillBlanksCompleted =>
        FillInBlanksScreen(service: widget.service),
      LearningActivityType.challengeCompleted =>
        DailyChallengeScreen(service: widget.service),
      _ => QuizScreen(service: widget.service),
    };

    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear learning history?'),
        content: const Text(
          'This removes your recorded activity timeline. Your vocabulary words and quiz totals stay saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      widget.service.clearLearningHistory();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Learning history cleared.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: widget.service,
      builder: (context, _) {
        final allEntries = widget.service.learningHistory;
        final query = _searchController.text.trim().toLowerCase();
        final filtered = allEntries.where((entry) {
          if (_selectedType != null && entry.type != _selectedType) {
            return false;
          }
          if (query.isEmpty) return true;
          return entry.title.toLowerCase().contains(query) ||
              entry.subtitle.toLowerCase().contains(query) ||
              entry.type.label.toLowerCase().contains(query);
        }).toList(growable: false);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Learning History'),
            actions: [
              if (allEntries.isNotEmpty)
                IconButton(
                  tooltip: 'Clear history',
                  onPressed: _confirmClearAll,
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
            ],
          ),
          body: ResponsiveContent(
            maxWidth: LexivoBreakpoints.maxReadingWidth,
            child: allEntries.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(LexivoSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.history,
                            size: 64,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: LexivoSpacing.md),
                          Text(
                            'No learning history yet',
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: LexivoSpacing.xs),
                          Text(
                            'Words you revisit, flashcards you review, quizzes, and challenges will appear here automatically.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: LexivoSpacing.lg),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: LexivoSpacing.sm,
                            runSpacing: LexivoSpacing.xs,
                            children: [
                              FilledButton.icon(
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        QuizScreen(service: widget.service),
                                  ),
                                ),
                                icon: const Icon(Icons.quiz_outlined),
                                label: const Text('Take Quiz'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => DailyChallengeScreen(
                                      service: widget.service,
                                    ),
                                  ),
                                ),
                                icon: const Icon(Icons.emoji_events_outlined),
                                label: const Text('Daily Challenge'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                : Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          LexivoSpacing.md,
                          LexivoSpacing.sm,
                          LexivoSpacing.md,
                          LexivoSpacing.xs,
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Search studied words & activities...',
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
                          padding: const EdgeInsets.symmetric(
                            horizontal: LexivoSpacing.md,
                            vertical: LexivoSpacing.xxs,
                          ),
                          child: Row(
                            children: [
                              ChoiceChip(
                                label: Text('All (${allEntries.length})'),
                                selected: _selectedType == null,
                                onSelected: (_) =>
                                    setState(() => _selectedType = null),
                              ),
                              const SizedBox(width: LexivoSpacing.xs),
                              ...LearningActivityType.values.map(
                                (type) => Padding(
                                  padding: const EdgeInsets.only(
                                    right: LexivoSpacing.xs,
                                  ),
                                  child: ChoiceChip(
                                    label: Text(type.label),
                                    selected: _selectedType == type,
                                    onSelected: (_) =>
                                        setState(() => _selectedType = type),
                                  ),
                                ),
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
                                  padding:
                                      const EdgeInsets.all(LexivoSpacing.xl),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'No history entries match your filter.',
                                        style: theme.textTheme.bodyLarge,
                                      ),
                                      const SizedBox(height: LexivoSpacing.sm),
                                      OutlinedButton(
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => _selectedType = null);
                                        },
                                        child: const Text('Reset filters'),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.all(LexivoSpacing.md),
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: LexivoSpacing.xs),
                                itemBuilder: (context, index) {
                                  final entry = filtered[index];
                                  final (icon, color) =
                                      _styleForType(context, entry.type);
                                  return Dismissible(
                                    key: ValueKey(entry.id),
                                    direction: DismissDirection.endToStart,
                                    background: Container(
                                      alignment: Alignment.centerRight,
                                      padding: const EdgeInsets.only(
                                        right: LexivoSpacing.lg,
                                      ),
                                      decoration: BoxDecoration(
                                        color: scheme.errorContainer,
                                        borderRadius: LexivoRadii.lgAll,
                                      ),
                                      child: Icon(
                                        Icons.delete_outline,
                                        color: scheme.onErrorContainer,
                                      ),
                                    ),
                                    onDismissed: (_) => widget.service
                                        .removeHistoryEntry(entry.id),
                                    child: Card(
                                      clipBehavior: Clip.antiAlias,
                                      child: ListTile(
                                        leading: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color:
                                                color.withValues(alpha: 0.14),
                                            borderRadius: LexivoRadii.smAll,
                                          ),
                                          child: Icon(
                                            icon,
                                            size: 20,
                                            color: color,
                                          ),
                                        ),
                                        title: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                entry.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(
                                              width: LexivoSpacing.xs,
                                            ),
                                            Text(
                                              entry.type.label,
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(color: color),
                                            ),
                                          ],
                                        ),
                                        subtitle: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              entry.subtitle,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              _formatTimestamp(entry.timestamp),
                                              style: theme.textTheme.labelSmall,
                                            ),
                                          ],
                                        ),
                                        isThreeLine: true,
                                        trailing: const Icon(
                                          Icons.chevron_right,
                                        ),
                                        onTap: () => _revisitEntry(entry),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
