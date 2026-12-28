import 'package:flutter/material.dart';

import '../models/word_entry.dart';
import '../services/lexicon_service.dart';
import '../theme/lexivo_spacing.dart';

class AddWordSheet extends StatefulWidget {
  const AddWordSheet({
    super.key,
    required this.onSave,
    this.initialWord,
    this.prefilledTerm,
  });

  final WordEntry? initialWord;
  final String? prefilledTerm;
  final void Function({
    required String term,
    required String phonetic,
    required String partOfSpeech,
    required String definition,
    required String example,
    required String simpleExplanation,
    required WordDifficulty difficulty,
    required LexivoCategory category,
    required List<String> synonyms,
  }) onSave;

  static Future<void> show(
    BuildContext context, {
    WordEntry? initialWord,
    String? prefilledTerm,
    required void Function({
      required String term,
      required String phonetic,
      required String partOfSpeech,
      required String definition,
      required String example,
      required String simpleExplanation,
      required WordDifficulty difficulty,
      required LexivoCategory category,
      required List<String> synonyms,
    }) onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => AddWordSheet(
        initialWord: initialWord,
        prefilledTerm: prefilledTerm,
        onSave: onSave,
      ),
    );
  }

  @override
  State<AddWordSheet> createState() => _AddWordSheetState();
}

class _AddWordSheetState extends State<AddWordSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _termController;
  late final TextEditingController _phoneticController;
  late final TextEditingController _definitionController;
  late final TextEditingController _exampleController;
  late final TextEditingController _explanationController;
  late final TextEditingController _synonymsController;
  late String _partOfSpeech;
  late WordDifficulty _difficulty;
  late LexivoCategory _category;

  bool get _isEditing => widget.initialWord != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialWord;
    _termController = TextEditingController(
      text: initial?.term ?? widget.prefilledTerm ?? '',
    );
    _phoneticController = TextEditingController(text: initial?.phonetic ?? '');
    _definitionController =
        TextEditingController(text: initial?.definition ?? '');
    _exampleController = TextEditingController(text: initial?.example ?? '');
    _explanationController =
        TextEditingController(text: initial?.simpleExplanation ?? '');
    _synonymsController = TextEditingController(
      text: initial?.synonyms.join(', ') ?? '',
    );
    _partOfSpeech = initial != null &&
            LexiconService.partsOfSpeech.contains(initial.partOfSpeech)
        ? initial.partOfSpeech
        : LexiconService.partsOfSpeech.first;
    _difficulty = initial?.difficulty ?? WordDifficulty.intermediate;
    _category = initial?.category ?? LexivoCategory.dailyLife;
  }

  @override
  void dispose() {
    _termController.dispose();
    _phoneticController.dispose();
    _definitionController.dispose();
    _exampleController.dispose();
    _explanationController.dispose();
    _synonymsController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final synonyms = _synonymsController.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);

    widget.onSave(
      term: _termController.text.trim(),
      phonetic: _phoneticController.text.trim(),
      partOfSpeech: _partOfSpeech,
      definition: _definitionController.text.trim(),
      example: _exampleController.text.trim(),
      simpleExplanation: _explanationController.text.trim(),
      difficulty: _difficulty,
      category: _category,
      synonyms: synonyms,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        LexivoSpacing.lg,
        LexivoSpacing.xxs,
        LexivoSpacing.lg,
        LexivoSpacing.lg + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit Word' : 'Add New Word',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: LexivoSpacing.md),
              TextFormField(
                controller: _termController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Word *',
                  hintText: 'e.g. Serendipity',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a word.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: LexivoSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _phoneticController,
                      decoration: const InputDecoration(
                        labelText: 'Pronunciation',
                        hintText: '/ˌser.ənˈdɪp.ɪ.ti/',
                      ),
                    ),
                  ),
                  const SizedBox(width: LexivoSpacing.sm),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _partOfSpeech,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Part of speech',
                      ),
                      items: LexiconService.partsOfSpeech
                          .map(
                            (pos) => DropdownMenuItem(
                              value: pos,
                              child: Text(pos),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _partOfSpeech = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: LexivoSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<WordDifficulty>(
                      initialValue: _difficulty,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Difficulty',
                      ),
                      items: WordDifficulty.values
                          .map(
                            (diff) => DropdownMenuItem(
                              value: diff,
                              child: Text(diff.label),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _difficulty = value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: LexivoSpacing.sm),
                  Expanded(
                    child: DropdownButtonFormField<LexivoCategory>(
                      initialValue: _category,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                      ),
                      items: LexivoCategory.values
                          .map(
                            (cat) => DropdownMenuItem(
                              value: cat,
                              child: Text(cat.label),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _category = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: LexivoSpacing.sm),
              TextFormField(
                controller: _definitionController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Meaning *',
                  hintText: 'Clear, concise meaning of the word',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a definition.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: LexivoSpacing.sm),
              TextFormField(
                controller: _exampleController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Example sentence',
                  hintText: 'Use the word in context',
                ),
              ),
              const SizedBox(height: LexivoSpacing.sm),
              TextFormField(
                controller: _explanationController,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Simple explanation (for beginners)',
                  hintText: 'Explain in everyday words how to use it',
                ),
              ),
              const SizedBox(height: LexivoSpacing.sm),
              TextFormField(
                controller: _synonymsController,
                decoration: const InputDecoration(
                  labelText: 'Synonyms (comma separated)',
                  hintText: 'chance, fortune, luck',
                ),
              ),
              const SizedBox(height: LexivoSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: LexivoSpacing.xs),
                  FilledButton.icon(
                    onPressed: _submit,
                    icon: Icon(_isEditing ? Icons.save_outlined : Icons.add),
                    label: Text(_isEditing ? 'Save Changes' : 'Add Word'),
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
