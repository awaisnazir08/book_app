import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/app_theme.dart';
import '../services/paragraph_service.dart';
import '../models/paragraph.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final _paragraphService = ParagraphService();
  final PageController _pageController = PageController();
  List<Paragraph> _paragraphs = [];
  bool _isLoading = true;
  int _currentPage = 0;

  // Background colors for cards (cycling)
  static const List<List<Color>> _cardGradients = [
    [Color(0xFF1A1A2E), Color(0xFF16213E)],
    [Color(0xFF0F3460), Color(0xFF1A1A2E)],
    [Color(0xFF2C3E50), Color(0xFF3498DB)],
    [Color(0xFF1B2838), Color(0xFF2E4057)],
    [Color(0xFF232526), Color(0xFF414345)],
    [Color(0xFF0F2027), Color(0xFF203A43)],
    [Color(0xFF1F1C2C), Color(0xFF928DAB)],
    [Color(0xFF0C0C1D), Color(0xFF1B1B3A)],
  ];

  @override
  void initState() {
    super.initState();
    _loadParagraphs();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadParagraphs() async {
    setState(() => _isLoading = true);
    try {
      final paragraphs = await _paragraphService.getRandomParagraphs(limit: 50);
      setState(() {
        _paragraphs = paragraphs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleLike(Paragraph paragraph) async {
    HapticFeedback.lightImpact();
    final newState = !paragraph.isLiked;
    setState(() {
      paragraph.isLiked = newState;
      if (newState) paragraph.isDisliked = false;
    });
    await _paragraphService.toggleLike(paragraph.id, newState);
  }

  Future<void> _handleDislike(Paragraph paragraph) async {
    HapticFeedback.lightImpact();
    final newState = !paragraph.isDisliked;
    setState(() {
      paragraph.isDisliked = newState;
      if (newState) paragraph.isLiked = false;
    });
    await _paragraphService.toggleDislike(paragraph.id, newState);
  }

  Future<void> _handleBookmark(Paragraph paragraph) async {
    HapticFeedback.mediumImpact();
    final newState = !paragraph.isBookmarked;
    setState(() => paragraph.isBookmarked = newState);
    await _paragraphService.toggleBookmark(paragraph.id, newState);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal),
            )
          : _paragraphs.isEmpty
              ? _buildEmptyState()
              : _buildFeed(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_stories_outlined,
              size: 80, color: Colors.white.withValues(alpha: 0.3)),
          const SizedBox(height: 20),
          Text(
            'No snippets yet',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add some book snippets to get started',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.4),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeed() {
    return Stack(
      children: [
        // Vertical PageView for TikTok-style scrolling
        PageView.builder(
          controller: _pageController,
          scrollDirection: Axis.vertical,
          itemCount: _paragraphs.length,
          onPageChanged: (index) {
            setState(() => _currentPage = index);
          },
          itemBuilder: (context, index) {
            final paragraph = _paragraphs[index];
            final gradient = _cardGradients[index % _cardGradients.length];
            return _buildSnippetPage(paragraph, gradient, index);
          },
        ),
        // Top bar overlay
        _buildTopBar(),
        // Page indicator
        Positioned(
          right: 16,
          top: MediaQuery.of(context).size.height * 0.4,
          child: _buildPageIndicator(),
        ),
      ],
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 8,
          left: 20,
          right: 20,
          bottom: 12,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.6),
              Colors.transparent,
            ],
          ),
        ),
        child: Row(
          children: [
            Text(
              'Snippets',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
                fontFamily: 'Playfair Display',
                letterSpacing: -0.5,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_currentPage + 1} / ${_paragraphs.length}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    if (_paragraphs.length <= 1) return const SizedBox.shrink();
    final visibleDots = 5;
    final totalDots = _paragraphs.length;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        visibleDots.clamp(0, totalDots),
        (i) {
          int dotIndex;
          if (totalDots <= visibleDots) {
            dotIndex = i;
          } else if (_currentPage < visibleDots ~/ 2) {
            dotIndex = i;
          } else if (_currentPage > totalDots - visibleDots ~/ 2 - 1) {
            dotIndex = totalDots - visibleDots + i;
          } else {
            dotIndex = _currentPage - visibleDots ~/ 2 + i;
          }

          final isActive = dotIndex == _currentPage;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.symmetric(vertical: 2),
            width: 4,
            height: isActive ? 24 : 8,
            decoration: BoxDecoration(
              color: isActive
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSnippetPage(
      Paragraph paragraph, List<Color> gradient, int index) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 60),
              // Book & Author chip
              if (paragraph.bookTitle != null || paragraph.bookAuthor != null)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.menu_book_rounded,
                          color: AppTheme.accentGold, size: 16),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          paragraph.bookTitle ?? 'Unknown Book',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              const Spacer(flex: 1),
              // Main content
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
                  border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Column(
                  children: [
                    // Quote mark
                    Icon(Icons.format_quote_rounded,
                        color: AppTheme.accentGold.withValues(alpha: 0.6),
                        size: 36),
                    const SizedBox(height: 16),
                    Text(
                      paragraph.content,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontSize: 18,
                        height: 1.8,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Author attribution
                    if (paragraph.bookAuthor != null) ...[
                      Container(
                        width: 40,
                        height: 1,
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '— ${paragraph.bookAuthor}',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Spacer(flex: 1),
              // Action buttons
              _buildActionBar(paragraph),
              const SizedBox(height: 24),
              // Swipe hint
              if (index == 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.keyboard_arrow_up_rounded,
                          color: Colors.white.withValues(alpha: 0.3),
                          size: 20),
                      const SizedBox(width: 4),
                      Text(
                        'Swipe up for more',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.3),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionBar(Paragraph paragraph) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionButton(
            icon: paragraph.isLiked
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            color: paragraph.isLiked ? AppTheme.accentRose : Colors.white70,
            label: 'Like',
            onTap: () => _handleLike(paragraph),
            isActive: paragraph.isLiked,
          ),
          Container(
            width: 1,
            height: 24,
            color: Colors.white.withValues(alpha: 0.1),
          ),
          _buildActionButton(
            icon: paragraph.isDisliked
                ? Icons.thumb_down_rounded
                : Icons.thumb_down_outlined,
            color: paragraph.isDisliked
                ? Colors.orangeAccent
                : Colors.white70,
            label: 'Pass',
            onTap: () => _handleDislike(paragraph),
            isActive: paragraph.isDisliked,
          ),
          Container(
            width: 1,
            height: 24,
            color: Colors.white.withValues(alpha: 0.1),
          ),
          _buildActionButton(
            icon: paragraph.isBookmarked
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            color: paragraph.isBookmarked ? AppTheme.accentGold : Colors.white70,
            label: 'Save',
            onTap: () => _handleBookmark(paragraph),
            isActive: paragraph.isBookmarked,
          ),
          Container(
            width: 1,
            height: 24,
            color: Colors.white.withValues(alpha: 0.1),
          ),
          _buildActionButton(
            icon: Icons.share_rounded,
            color: Colors.white70,
            label: 'Share',
            onTap: () {
              // Copy to clipboard
              Clipboard.setData(ClipboardData(
                text:
                    '"${paragraph.content}"\n\n— ${paragraph.bookAuthor ?? 'Unknown'}, ${paragraph.bookTitle ?? 'Unknown'}',
              ));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Copied to clipboard'),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  backgroundColor: AppTheme.accentBlue,
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            isActive: false,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
    required bool isActive,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isActive ? 1.2 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
