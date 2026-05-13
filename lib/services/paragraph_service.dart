import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/paragraph.dart';
import '../models/book.dart';

class ParagraphService {
  final SupabaseClient _supabase = Supabase.instance.client;

  String? get _userId => _supabase.auth.currentUser?.id;

  // ─── Fetch paragraphs with book info ───
  Future<List<Paragraph>> getParagraphs(String bookId) async {
    final response = await _supabase
        .from('paragraphs')
        .select('*, books(title, author)')
        .eq('book_id', bookId)
        .order('paragraph_number');

    final paragraphs = (response as List)
        .map((json) => Paragraph.fromJson(json))
        .toList();

    await _loadUserInteractions(paragraphs);
    return paragraphs;
  }

  // ─── Fetch ALL paragraphs across all books (for feed) ───
  Future<List<Paragraph>> getAllParagraphs({int limit = 50, int offset = 0}) async {
    final response = await _supabase
        .from('paragraphs')
        .select('*, books(title, author)')
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    final paragraphs = (response as List)
        .map((json) => Paragraph.fromJson(json))
        .toList();

    await _loadUserInteractions(paragraphs);
    return paragraphs;
  }

  // ─── Get random/shuffled paragraphs for discovery ───
  Future<List<Paragraph>> getRandomParagraphs({int limit = 20}) async {
    final response = await _supabase
        .from('paragraphs')
        .select('*, books(title, author)')
        .limit(limit);

    final paragraphs = (response as List)
        .map((json) => Paragraph.fromJson(json))
        .toList();

    paragraphs.shuffle();
    await _loadUserInteractions(paragraphs);
    return paragraphs;
  }

  // ─── Get all books ───
  Future<List<Book>> getAllBooks() async {
    final response = await _supabase
        .from('books')
        .select()
        .order('title');

    return (response as List).map((json) => Book.fromJson(json)).toList();
  }

  // ─── Get book by ID ───
  Future<Book?> getBookById(String bookId) async {
    final response = await _supabase
        .from('books')
        .select()
        .eq('id', bookId)
        .maybeSingle();

    return response != null ? Book.fromJson(response) : null;
  }

  // ─── Get bookmarked paragraphs ───
  Future<List<Paragraph>> getBookmarkedParagraphs() async {
    if (_userId == null) return [];

    final bookmarkResponse = await _supabase
        .from('user_bookmarks')
        .select('paragraph_id')
        .eq('user_id', _userId!)
        .order('created_at', ascending: false);

    final paragraphIds = (bookmarkResponse as List)
        .map((e) => e['paragraph_id'] as String)
        .toList();

    if (paragraphIds.isEmpty) return [];

    final response = await _supabase
        .from('paragraphs')
        .select('*, books(title, author)')
        .inFilter('id', paragraphIds);

    final paragraphs = (response as List)
        .map((json) => Paragraph.fromJson(json))
        .toList();

    for (var p in paragraphs) {
      p.isBookmarked = true;
    }
    await _loadLikesAndDislikes(paragraphs);

    // Sort by original bookmark order
    paragraphs.sort((a, b) {
      final aIndex = paragraphIds.indexOf(a.id);
      final bIndex = paragraphIds.indexOf(b.id);
      return aIndex.compareTo(bIndex);
    });

    return paragraphs;
  }

  // ─── Get liked paragraphs ───
  Future<List<Paragraph>> getLikedParagraphs() async {
    if (_userId == null) return [];

    final likeResponse = await _supabase
        .from('user_likes')
        .select('paragraph_id')
        .eq('user_id', _userId!)
        .order('created_at', ascending: false);

    final paragraphIds = (likeResponse as List)
        .map((e) => e['paragraph_id'] as String)
        .toList();

    if (paragraphIds.isEmpty) return [];

    final response = await _supabase
        .from('paragraphs')
        .select('*, books(title, author)')
        .inFilter('id', paragraphIds);

    final paragraphs = (response as List)
        .map((json) => Paragraph.fromJson(json))
        .toList();

    for (var p in paragraphs) {
      p.isLiked = true;
    }
    await _loadBookmarks(paragraphs);

    paragraphs.sort((a, b) {
      final aIndex = paragraphIds.indexOf(a.id);
      final bIndex = paragraphIds.indexOf(b.id);
      return aIndex.compareTo(bIndex);
    });

    return paragraphs;
  }

  // ─── Statistics ───
  Future<Map<String, int>> getUserStats() async {
    if (_userId == null) return {'likes': 0, 'dislikes': 0, 'bookmarks': 0, 'snippets': 0};

    final likes = await _supabase
        .from('user_likes')
        .select('id')
        .eq('user_id', _userId!);

    final dislikes = await _supabase
        .from('user_dislikes')
        .select('id')
        .eq('user_id', _userId!);

    final bookmarks = await _supabase
        .from('user_bookmarks')
        .select('id')
        .eq('user_id', _userId!);

    return {
      'likes': (likes as List).length,
      'dislikes': (dislikes as List).length,
      'bookmarks': (bookmarks as List).length,
    };
  }

  // ─── Get stats grouped by book ───
  Future<List<Map<String, dynamic>>> getStatsByBook() async {
    if (_userId == null) return [];

    final bookmarks = await _supabase
        .from('user_bookmarks')
        .select('paragraph_id, paragraphs(book_id, books(title, author))')
        .eq('user_id', _userId!);

    final likes = await _supabase
        .from('user_likes')
        .select('paragraph_id, paragraphs(book_id, books(title, author))')
        .eq('user_id', _userId!);

    Map<String, Map<String, dynamic>> bookStats = {};

    for (var item in (bookmarks as List)) {
      final para = item['paragraphs'];
      if (para != null && para['books'] != null) {
        final bookId = para['book_id'];
        final bookTitle = para['books']['title'] ?? 'Unknown';
        bookStats.putIfAbsent(bookId, () => {
          'bookId': bookId,
          'title': bookTitle,
          'author': para['books']['author'] ?? 'Unknown',
          'bookmarks': 0,
          'likes': 0,
        });
        bookStats[bookId]!['bookmarks'] = (bookStats[bookId]!['bookmarks'] as int) + 1;
      }
    }

    for (var item in (likes as List)) {
      final para = item['paragraphs'];
      if (para != null && para['books'] != null) {
        final bookId = para['book_id'];
        final bookTitle = para['books']['title'] ?? 'Unknown';
        bookStats.putIfAbsent(bookId, () => {
          'bookId': bookId,
          'title': bookTitle,
          'author': para['books']['author'] ?? 'Unknown',
          'bookmarks': 0,
          'likes': 0,
        });
        bookStats[bookId]!['likes'] = (bookStats[bookId]!['likes'] as int) + 1;
      }
    }

    return bookStats.values.toList();
  }

  // ─── Add a new snippet ───
  Future<void> addSnippet({
    required String content,
    required String bookId,
  }) async {
    // Get the next paragraph number for this book
    final existing = await _supabase
        .from('paragraphs')
        .select('paragraph_number')
        .eq('book_id', bookId)
        .order('paragraph_number', ascending: false)
        .limit(1)
        .maybeSingle();

    final nextNumber = (existing?['paragraph_number'] ?? 0) + 1;

    await _supabase.from('paragraphs').insert({
      'book_id': bookId,
      'content': content,
      'paragraph_number': nextNumber,
    });
  }

  // ─── Add a new book ───
  Future<Book> addBook({
    required String title,
    required String author,
    String? description,
  }) async {
    final response = await _supabase.from('books').insert({
      'title': title,
      'author': author,
      'description': description,
    }).select().single();

    return Book.fromJson(response);
  }

  // ─── Load user interactions ───
  Future<void> _loadUserInteractions(List<Paragraph> paragraphs) async {
    if (_userId == null || paragraphs.isEmpty) return;

    final paragraphIds = paragraphs.map((p) => p.id).toList();

    final likes = await _supabase
        .from('user_likes')
        .select('paragraph_id')
        .eq('user_id', _userId!)
        .inFilter('paragraph_id', paragraphIds);

    final dislikes = await _supabase
        .from('user_dislikes')
        .select('paragraph_id')
        .eq('user_id', _userId!)
        .inFilter('paragraph_id', paragraphIds);

    final bookmarks = await _supabase
        .from('user_bookmarks')
        .select('paragraph_id')
        .eq('user_id', _userId!)
        .inFilter('paragraph_id', paragraphIds);

    final likedIds = (likes as List).map((e) => e['paragraph_id']).toSet();
    final dislikedIds = (dislikes as List).map((e) => e['paragraph_id']).toSet();
    final bookmarkedIds = (bookmarks as List).map((e) => e['paragraph_id']).toSet();

    for (var paragraph in paragraphs) {
      paragraph.isLiked = likedIds.contains(paragraph.id);
      paragraph.isDisliked = dislikedIds.contains(paragraph.id);
      paragraph.isBookmarked = bookmarkedIds.contains(paragraph.id);
    }
  }

  Future<void> _loadLikesAndDislikes(List<Paragraph> paragraphs) async {
    if (_userId == null || paragraphs.isEmpty) return;
    final ids = paragraphs.map((p) => p.id).toList();

    final likes = await _supabase
        .from('user_likes')
        .select('paragraph_id')
        .eq('user_id', _userId!)
        .inFilter('paragraph_id', ids);

    final dislikes = await _supabase
        .from('user_dislikes')
        .select('paragraph_id')
        .eq('user_id', _userId!)
        .inFilter('paragraph_id', ids);

    final likedIds = (likes as List).map((e) => e['paragraph_id']).toSet();
    final dislikedIds = (dislikes as List).map((e) => e['paragraph_id']).toSet();

    for (var p in paragraphs) {
      p.isLiked = likedIds.contains(p.id);
      p.isDisliked = dislikedIds.contains(p.id);
    }
  }

  Future<void> _loadBookmarks(List<Paragraph> paragraphs) async {
    if (_userId == null || paragraphs.isEmpty) return;
    final ids = paragraphs.map((p) => p.id).toList();

    final bookmarks = await _supabase
        .from('user_bookmarks')
        .select('paragraph_id')
        .eq('user_id', _userId!)
        .inFilter('paragraph_id', ids);

    final bookmarkedIds = (bookmarks as List).map((e) => e['paragraph_id']).toSet();

    for (var p in paragraphs) {
      p.isBookmarked = bookmarkedIds.contains(p.id);
    }
  }

  // ─── Toggle actions ───
  Future<void> toggleLike(String paragraphId, bool isLiked) async {
    if (_userId == null) return;

    if (isLiked) {
      await _supabase.from('user_likes').insert({
        'user_id': _userId,
        'paragraph_id': paragraphId,
      });
      await _supabase
          .from('user_dislikes')
          .delete()
          .eq('user_id', _userId!)
          .eq('paragraph_id', paragraphId);
    } else {
      await _supabase
          .from('user_likes')
          .delete()
          .eq('user_id', _userId!)
          .eq('paragraph_id', paragraphId);
    }
  }

  Future<void> toggleDislike(String paragraphId, bool isDisliked) async {
    if (_userId == null) return;

    if (isDisliked) {
      await _supabase.from('user_dislikes').insert({
        'user_id': _userId,
        'paragraph_id': paragraphId,
      });
      await _supabase
          .from('user_likes')
          .delete()
          .eq('user_id', _userId!)
          .eq('paragraph_id', paragraphId);
    } else {
      await _supabase
          .from('user_dislikes')
          .delete()
          .eq('user_id', _userId!)
          .eq('paragraph_id', paragraphId);
    }
  }

  Future<void> toggleBookmark(String paragraphId, bool isBookmarked) async {
    if (_userId == null) return;

    if (isBookmarked) {
      await _supabase.from('user_bookmarks').insert({
        'user_id': _userId,
        'paragraph_id': paragraphId,
      });
    } else {
      await _supabase
          .from('user_bookmarks')
          .delete()
          .eq('user_id', _userId!)
          .eq('paragraph_id', paragraphId);
    }
  }

  Future<String?> getFirstBookId() async {
    final response = await _supabase
        .from('books')
        .select('id')
        .limit(1)
        .maybeSingle();
    
    return response?['id'];
  }
}
