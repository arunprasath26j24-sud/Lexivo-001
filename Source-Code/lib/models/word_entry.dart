import 'package:flutter/foundation.dart';

@immutable
class WordEntry {
  const WordEntry({
    required this.id,
    required this.term,
    required this.phonetic,
    required this.partOfSpeech,
    required this.definition,
    required this.example,
    this.synonyms = const [],
    this.isSaved = false,
    this.isMastered = false,
  });

  final String id;
  final String term;
  final String phonetic;
  final String partOfSpeech;
  final String definition;
  final String example;
  final List<String> synonyms;
  final bool isSaved;
  final bool isMastered;

  WordEntry copyWith({
    String? id,
    String? term,
    String? phonetic,
    String? partOfSpeech,
    String? definition,
    String? example,
    List<String>? synonyms,
    bool? isSaved,
    bool? isMastered,
  }) {
    return WordEntry(
      id: id ?? this.id,
      term: term ?? this.term,
      phonetic: phonetic ?? this.phonetic,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      definition: definition ?? this.definition,
      example: example ?? this.example,
      synonyms: synonyms ?? this.synonyms,
      isSaved: isSaved ?? this.isSaved,
      isMastered: isMastered ?? this.isMastered,
    );
  }

  factory WordEntry.fromJson(Map<String, dynamic> json) {
    final rawSynonyms = json['synonyms'];
    return WordEntry(
      id: json['id'] as String? ?? '',
      term: json['term'] as String? ?? '',
      phonetic: json['phonetic'] as String? ?? '',
      partOfSpeech: json['partOfSpeech'] as String? ?? 'Noun',
      definition: json['definition'] as String? ?? '',
      example: json['example'] as String? ?? '',
      synonyms: rawSynonyms is List
          ? rawSynonyms.map((e) => e.toString()).toList(growable: false)
          : const [],
      isSaved: json['isSaved'] as bool? ?? false,
      isMastered: json['isMastered'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'term': term,
        'phonetic': phonetic,
        'partOfSpeech': partOfSpeech,
        'definition': definition,
        'example': example,
        'synonyms': synonyms,
        'isSaved': isSaved,
        'isMastered': isMastered,
      };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WordEntry &&
        other.id == id &&
        other.term == term &&
        other.phonetic == phonetic &&
        other.partOfSpeech == partOfSpeech &&
        other.definition == definition &&
        other.example == example &&
        listEquals(other.synonyms, synonyms) &&
        other.isSaved == isSaved &&
        other.isMastered == isMastered;
  }

  @override
  int get hashCode => Object.hash(
        id,
        term,
        phonetic,
        partOfSpeech,
        definition,
        example,
        Object.hashAll(synonyms),
        isSaved,
        isMastered,
      );
}
