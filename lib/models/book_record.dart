class BookRecord {
  const BookRecord({
    this.id,
    required this.title,
    required this.author,
    required this.code,
    required this.price,
    required this.createdAt,
  });

  final int? id;
  final String title;
  final String author;
  final String code;
  final double price;
  final DateTime createdAt;

  BookRecord copyWith({
    int? id,
    String? title,
    String? author,
    String? code,
    double? price,
    DateTime? createdAt,
  }) {
    return BookRecord(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      code: code ?? this.code,
      price: price ?? this.price,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'code': code,
      'price': price,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory BookRecord.fromMap(Map<String, Object?> map) {
    return BookRecord(
      id: map['id'] as int?,
      title: map['title'] as String,
      author: map['author'] as String,
      code: map['code'] as String,
      price: (map['price'] as num).toDouble(),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
