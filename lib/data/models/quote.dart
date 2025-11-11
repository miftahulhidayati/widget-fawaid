class Quote {
  const Quote({
    this.id,
    required this.text,
    required this.source,
  });

  final int? id;
  final String text;
  final String source;

  Quote copyWith({
    int? id,
    String? text,
    String? source,
  }) {
    return Quote(
      id: id ?? this.id,
      text: text ?? this.text,
      source: source ?? this.source,
    );
  }

  factory Quote.fromMap(Map<String, Object?> map) {
    return Quote(
      id: map['id'] as int?,
      text: map['text'] as String,
      source: map['source'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'text': text,
      'source': source,
    };
  }
}
