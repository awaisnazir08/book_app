import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../services/paragraph_service.dart';
import '../models/book.dart';

class AddSnippetScreen extends StatefulWidget {
  const AddSnippetScreen({super.key});

  @override
  State<AddSnippetScreen> createState() => _AddSnippetScreenState();
}

class _AddSnippetScreenState extends State<AddSnippetScreen> {
  final _paragraphService = ParagraphService();
  final _contentController = TextEditingController();
  final _newBookTitleController = TextEditingController();
  final _newBookAuthorController = TextEditingController();
  final _newBookDescController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  List<Book> _books = [];
  Book? _selectedBook;
  bool _isCreatingNewBook = false;
  bool _isLoading = false;
  bool _isBooksLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBooks();
    _contentController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _contentController.dispose();
    _newBookTitleController.dispose();
    _newBookAuthorController.dispose();
    _newBookDescController.dispose();
    super.dispose();
  }

  Future<void> _loadBooks() async {
    try {
      final books = await _paragraphService.getAllBooks();
      setState(() {
        _books = books;
        _isBooksLoading = false;
      });
    } catch (e) {
      setState(() => _isBooksLoading = false);
    }
  }

  Future<void> _saveSnippet() async {
    if (!_formKey.currentState!.validate()) return;

    // If not creating new book, snippet content is required
    if (!_isCreatingNewBook && _contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter snippet content'),
          backgroundColor: AppTheme.accentRose,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Capture references before async gap to avoid deactivated widget lookups
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final contentText = _contentController.text.trim();

    try {
      String bookId;

      if (_isCreatingNewBook) {
        final newBook = await _paragraphService.addBook(
          title: _newBookTitleController.text.trim(),
          author: _newBookAuthorController.text.trim(),
          description: _newBookDescController.text.trim().isEmpty
              ? null
              : _newBookDescController.text.trim(),
        );
        bookId = newBook.id;
      } else {
        bookId = _selectedBook!.id;
      }

      // Only add snippet if content is provided
      if (contentText.isNotEmpty) {
        await _paragraphService.addSnippet(
          content: contentText,
          bookId: bookId,
        );
      }

      final message = contentText.isNotEmpty
          ? 'Snippet added successfully!'
          : 'Book created successfully!';
      messenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Text(message),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          backgroundColor: AppTheme.accentGreen,
        ),
      );
      navigator.pop(true);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Failed to save: $e'),
          backgroundColor: AppTheme.accentRose,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text('Add Snippet'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isBooksLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header illustration
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: AppTheme.accentGradient,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusLarge),
                        ),
                        child: const Icon(Icons.edit_note_rounded,
                            color: Colors.white, size: 48),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Save a piece of wisdom',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: AppTheme.textSecondary),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Snippet content
                    Row(
                      children: [
                        Text(
                          'Snippet Content',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (_isCreatingNewBook)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: Text(
                              '(optional)',
                              style: TextStyle(
                                color: AppTheme.textMuted,
                                fontSize: 13,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusMedium),
                        boxShadow: AppTheme.softShadow,
                      ),
                      child: TextFormField(
                        controller: _contentController,
                        maxLines: 6,
                        decoration: InputDecoration(
                          hintText: _isCreatingNewBook
                              ? 'Enter a snippet (or leave empty to just create the book)...'
                              : 'Enter the paragraph or quote you want to save...',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMedium),
                            borderSide: const BorderSide(
                                color: AppTheme.accentTeal, width: 2),
                          ),
                          contentPadding: const EdgeInsets.all(20),
                        ),
                        validator: _isCreatingNewBook
                            ? null
                            : (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter the snippet content';
                                }
                                return null;
                              },
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Book selection
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Book',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        TextButton.icon(
                          onPressed: () {
                            setState(
                                () => _isCreatingNewBook = !_isCreatingNewBook);
                          },
                          icon: Icon(
                            _isCreatingNewBook
                                ? Icons.list_rounded
                                : Icons.add_rounded,
                            size: 18,
                          ),
                          label: Text(
                            _isCreatingNewBook
                                ? 'Select Existing'
                                : 'New Book',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    if (_isCreatingNewBook) ...[
                      // New book form
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMedium),
                          boxShadow: AppTheme.softShadow,
                          border: Border.all(
                              color:
                                  AppTheme.accentTeal.withValues(alpha: 0.3)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(Icons.auto_stories_rounded,
                                    color: AppTheme.accentTeal, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  'New Book Details',
                                  style: TextStyle(
                                    color: AppTheme.accentTeal,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _newBookTitleController,
                              decoration: InputDecoration(
                                labelText: 'Book Title',
                                hintText: 'Enter book title',
                                prefixIcon:
                                    const Icon(Icons.menu_book_rounded),
                                filled: true,
                                fillColor: AppTheme.surfaceLight,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              validator: _isCreatingNewBook
                                  ? (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Please enter the book title';
                                      }
                                      return null;
                                    }
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _newBookAuthorController,
                              decoration: InputDecoration(
                                labelText: 'Author',
                                hintText: 'Enter author name',
                                prefixIcon: const Icon(Icons.person_rounded),
                                filled: true,
                                fillColor: AppTheme.surfaceLight,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              validator: _isCreatingNewBook
                                  ? (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Please enter the author name';
                                      }
                                      return null;
                                    }
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _newBookDescController,
                              decoration: InputDecoration(
                                labelText: 'Description (optional)',
                                hintText: 'Brief description of the book',
                                prefixIcon:
                                    const Icon(Icons.description_rounded),
                                filled: true,
                                fillColor: AppTheme.surfaceLight,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              maxLines: 2,
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      // Existing book dropdown
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMedium),
                          boxShadow: AppTheme.softShadow,
                        ),
                        child: _books.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.all(20),
                                child: Center(
                                  child: Column(
                                    children: [
                                      Icon(Icons.library_books_rounded,
                                          color: AppTheme.textMuted, size: 32),
                                      const SizedBox(height: 8),
                                      Text(
                                        'No books yet. Create one!',
                                        style: TextStyle(
                                            color: AppTheme.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : DropdownButtonFormField<Book>(
                                initialValue: _selectedBook,
                                isExpanded: true,
                                menuMaxHeight: 300,
                                decoration: InputDecoration(
                                  prefixIcon:
                                      const Icon(Icons.menu_book_rounded),
                                  hintText: 'Select a book',
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 12),
                                ),
                                selectedItemBuilder: (context) {
                                  return _books.map((book) {
                                    return Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        book.author != null
                                            ? '${book.title} — ${book.author}'
                                            : book.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        maxLines: 1,
                                      ),
                                    );
                                  }).toList();
                                },
                                items: _books.map((book) {
                                  return DropdownMenuItem<Book>(
                                    value: book,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 4),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            book.title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (book.author != null)
                                            Text(
                                              'by ${book.author}',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                color:
                                                    AppTheme.textSecondary,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (book) {
                                  setState(() => _selectedBook = book);
                                },
                                validator: !_isCreatingNewBook
                                    ? (value) {
                                        if (value == null) {
                                          return 'Please select a book';
                                        }
                                        return null;
                                      }
                                    : null,
                              ),
                      ),
                    ],
                    const SizedBox(height: 36),

                    // Save button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveSnippet,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          backgroundColor: AppTheme.accentBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusMedium),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _isCreatingNewBook && _contentController.text.trim().isEmpty
                                        ? Icons.library_add_rounded
                                        : Icons.save_rounded,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _isCreatingNewBook && _contentController.text.trim().isEmpty
                                        ? 'Save Book'
                                        : _isCreatingNewBook
                                            ? 'Save Book & Snippet'
                                            : 'Save Snippet',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }
}
