class Word {
  final String? id; 
  final String term;
  final String translation;
  final String definition;
  final String language;
  final String notes;
  final String status; 
  final DateTime createdAt;
  final DateTime? lastReviewed;
  final DateTime? nextReview;

  const Word({
    this.id,
    required this.term,
    this.translation = '',
    this.definition = '',
    this.language = 'en',
    this.notes = '',
    this.status = 'new',
    required this.createdAt,
    this.lastReviewed,
    this.nextReview,
  });

  factory Word.fromJson(Map<String, dynamic> json) {
    return Word(
      id: (json['_id'] ?? json['id'])?.toString(),
      term: json['term'] as String? ?? '',
      translation: json['translation'] as String? ?? '',
      definition: json['definition'] as String? ?? '',
      language: json['language'] as String? ?? 'en',
      notes: json['notes'] as String? ?? '',
      status: json['status'] as String? ?? 'new',
      createdAt: _parseDate(json['createdAt']) ?? DateTime.now(),
      lastReviewed: _parseDate(json['lastReviewed']),
      nextReview: _parseDate(json['nextReview']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'term': term,
      'translation': translation,
      'definition': definition,
      'language': language,
      'notes': notes,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'lastReviewed': lastReviewed?.toIso8601String(),
      'nextReview': nextReview?.toIso8601String(),
    };
  }

  Word copyWith({
    String? id,
    String? term,
    String? translation,
    String? definition,
    String? language,
    String? notes,
    String? status,
    DateTime? lastReviewed,
    DateTime? nextReview,
  }) {
    return Word(
      id: id ?? this.id,
      term: term ?? this.term,
      translation: translation ?? this.translation,
      definition: definition ?? this.definition,
      language: language ?? this.language,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      nextReview: nextReview ?? this.nextReview,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}