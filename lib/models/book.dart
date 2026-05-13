class Book {
  final String id;
  final String title;
  final String? author;
  final String? description;
  final DateTime createdAt;
  int paragraphCount;

  Book({
    required this.id,
    required this.title,
    this.author,
    this.description,
    required this.createdAt,
    this.paragraphCount = 0,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      title: json['title'],
      author: json['author'],
      description: json['description'],
      createdAt: DateTime.parse(json['created_at']),
      paragraphCount: json['paragraph_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'author': author,
      'description': description,
    };
  }
}
