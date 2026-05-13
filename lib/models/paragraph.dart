class Paragraph {
  final String id;
  final String bookId;
  final String content;
  final int paragraphNumber;
  final DateTime createdAt;
  String? bookTitle;
  String? bookAuthor;
  bool isLiked;
  bool isDisliked;
  bool isBookmarked;

  Paragraph({
    required this.id,
    required this.bookId,
    required this.content,
    required this.paragraphNumber,
    required this.createdAt,
    this.bookTitle,
    this.bookAuthor,
    this.isLiked = false,
    this.isDisliked = false,
    this.isBookmarked = false,
  });

  factory Paragraph.fromJson(Map<String, dynamic> json) {
    String? bookTitle;
    String? bookAuthor;

    // Handle joined book data
    if (json['books'] != null && json['books'] is Map) {
      bookTitle = json['books']['title'];
      bookAuthor = json['books']['author'];
    }

    return Paragraph(
      id: json['id'],
      bookId: json['book_id'] ?? json['book-id'] ?? '',
      content: json['content'],
      paragraphNumber: json['paragraph_number'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      bookTitle: bookTitle ?? json['book_title'],
      bookAuthor: bookAuthor ?? json['book_author'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'book_id': bookId,
      'content': content,
      'paragraph_number': paragraphNumber,
    };
  }
}
