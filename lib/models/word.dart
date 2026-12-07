class Word {
  final String? id;
  final String? dictionaryId;

  final String term;
  final String translation;

  // Grammatical information
  final List<String> translations;
  final List<String> category;
  final List<String> referring;
  final List<String> genderDescriptor;

  // Gender variations
  final String? masculine;
  final String? feminine;

  // Verb conjugations
  final String? self;
  final String? otherDirect;
  final String? otherIndirect;
  final String? selfPlural;
  final String? othersPlural;

  // Supplementary information
  final String definition;
  final String language;
  final String notes;

  // Learning progress
  final String status;
  final int correctCount;
  final int incorrectCount;
  final int correctedCount;
  final DateTime createdAt;
  final DateTime? lastReviewed;
  final DateTime? nextReview;

  const Word({
    this.id,
    this.dictionaryId,
    required this.term,

    this.translation = '',
    this.translations = const [],
    this.category = const [],
    this.referring = const [],
    this.genderDescriptor = const [],

    this.masculine,
    this.feminine,

    this.self,
    this.otherDirect,
    this.otherIndirect,
    this.selfPlural,
    this.othersPlural,

    this.definition = '',
    this.language = 'es',
    this.notes = '',
    this.status = 'unfamiliar',
    this.correctCount = 0,
    this.incorrectCount = 0,
    this.correctedCount = 0,

    required this.createdAt,
    this.lastReviewed,
    this.nextReview,
  });

  factory Word.fromJson(Map<String, dynamic> json)
  {
    return Word(
      id: (json['_id'] ?? json['id'])?.toString(),
      dictionaryId: json['dictionaryId']?.toString(),

      term: json['term'] as String? ?? '',
      translation: json['translation'] as String? ?? '',

      translations: _parseStringList(json['translations']),
      category: _parseStringList(json['category']),
      referring: _parseStringList(json['referring']),
      genderDescriptor: _parseStringList(
          json['genderDescriptor']),

      masculine: json['masculine'] as String?,
      feminine: json['feminine'] as String?,

      self: json['self'] as String?,
      otherDirect: json['otherDirect'] as String?,
      otherIndirect: json['otherIndirect'] as String?,
      selfPlural: json['selfPlural'] as String?,
      othersPlural: json['othersPlural'] as String?,

      definition: json['definition'] as String? ?? '',
      language: json['language'] as String? ?? 'es',
      notes: json['notes'] as String? ?? '',
      status: _readStatus(json),
      correctCount: _readCount(json['correctCount']),
      incorrectCount: _readCount(json['incorrectCount']),
      correctedCount: _readCount(json['correctedCount']),

      createdAt: _parseDate(json['createdAt'])
          ?? DateTime.now(),
      lastReviewed: _parseDate(json['lastReviewed']),
      nextReview: _parseDate(json['nextReview']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (dictionaryId != null)
        'dictionaryId': dictionaryId,

      'term': term,
      'translation': translation,
      'translations': translations,
      'category': category,
      'referring': referring,
      'genderDescriptor': genderDescriptor,

      if (masculine != null) 'masculine': masculine,
      if (feminine != null) 'feminine': feminine,

      if (self != null) 'self': self,
      if (otherDirect != null) 'otherDirect': otherDirect,
      if (otherIndirect != null)
        'otherIndirect': otherIndirect,
      if (selfPlural != null) 'selfPlural': selfPlural,
      if (othersPlural != null) 'othersPlural': othersPlural,

      'definition': definition,
      'language': language,
      'notes': notes,
      'status': status,
      'masteryVersion': 1,
      'correctCount': correctCount,
      'incorrectCount': incorrectCount,
      'correctedCount': correctedCount,

      'createdAt': createdAt.toIso8601String(),
      'lastReviewed': lastReviewed?.toIso8601String(),
      'nextReview': nextReview?.toIso8601String(),
    };
  }

  Word copyWith({
    String? id,
    String? dictionaryId,
    String? term,
    String? translation,
    List<String>? translations,
    List<String>? category,
    List<String>? referring,
    List<String>? genderDescriptor,

    String? masculine,
    String? feminine,

    String? self,
    String? otherDirect,
    String? otherIndirect,
    String? selfPlural,
    String? othersPlural,

    String? definition,
    String? language,
    String? notes,
    String? status,
    int? correctCount,
    int? incorrectCount,
    int? correctedCount,
    DateTime? createdAt,
    DateTime? lastReviewed,
    DateTime? nextReview,
  }) {
    return Word(
      id: id ?? this.id,
      dictionaryId: dictionaryId ?? this.dictionaryId,
      term: term ?? this.term,
      translation: translation ?? this.translation,
      translations: translations ?? this.translations,
      category: category ?? this.category,
      referring: referring ?? this.referring,
      genderDescriptor:
      genderDescriptor ?? this.genderDescriptor,

      masculine: masculine ?? this.masculine,
      feminine: feminine ?? this.feminine,

      self: self ?? this.self,
      otherDirect: otherDirect ?? this.otherDirect,
      otherIndirect: otherIndirect ?? this.otherIndirect,
      selfPlural: selfPlural ?? this.selfPlural,
      othersPlural: othersPlural ?? this.othersPlural,

      definition: definition ?? this.definition,
      language: language ?? this.language,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      correctCount: correctCount ?? this.correctCount,
      incorrectCount: incorrectCount ?? this.incorrectCount,
      correctedCount: correctedCount ?? this.correctedCount,

      createdAt: createdAt ?? this.createdAt,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      nextReview: nextReview ?? this.nextReview,
    );
  }

  // Existing installs used "mastered" after just one correct answer.
  // Migrate those words to familiar, keeping their review dates.
  static String _readStatus(Map<String, dynamic> json) {
    final status = json['status'];
    if (status == 'mastered' && json['masteryVersion'] == null) {
      return 'familiar';
    }
    const levels = ['unfamiliar', 'learning', 'familiar', 'mastered'];
    return levels.contains(status) ? status as String : 'unfamiliar';
  }

  static int _readCount(dynamic value) =>
      value is int && value >= 0 ? value : 0;

  static DateTime? _parseDate(dynamic value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  static List<String> _parseStringList(dynamic value)
  {
    if (value is String)
      return [value];

    if (value is List)
      return List<String>.from(value);

    return [];
  }
}