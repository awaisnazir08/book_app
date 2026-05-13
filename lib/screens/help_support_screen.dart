import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: AppBar(
        title: const Text('Help & Support'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppTheme.textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // FAQ Section
            Text(
              'Frequently Asked Questions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildFAQItem(
              question: 'How do I save snippets?',
              answer:
                  'Tap the bookmark icon on any snippet card to save it to your Knowledge Vault. You can access all your saved snippets from the Knowledge Vault tab.',
            ),
            _buildFAQItem(
              question: 'What does "like" and "pass" do?',
              answer:
                  'Liking a snippet saves it to your favorites and helps us understand your preferences. Passing a snippet tells us you\'re not interested, and we won\'t show it again.',
            ),
            _buildFAQItem(
              question: 'How can I add my own snippets?',
              answer:
                  'Tap the + button on any screen to add your own book snippets. You can include the book title, author, and the text you want to save.',
            ),
            _buildFAQItem(
              question: 'Can I edit or delete my snippets?',
              answer:
                  'Yes! In your Knowledge Vault, tap on any snippet to view options for editing or deleting it.',
            ),
            _buildFAQItem(
              question: 'How do I track my reading progress?',
              answer:
                  'Visit the Statistics tab to see detailed insights about your reading habits, including books read, favorite genres, and reading streaks.',
            ),
            const SizedBox(height: 32),
            // Contact Section
            Text(
              'Contact Us',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildContactCard(
              icon: Icons.email_rounded,
              title: 'Email Support',
              subtitle: 'support@bookapp.com',
              color: AppTheme.accentTeal,
              onTap: () => _launchEmail('support@bookapp.com'),
            ),
            _buildContactCard(
              icon: Icons.bug_report_rounded,
              title: 'Report a Bug',
              subtitle: 'Help us improve the app',
              color: AppTheme.accentRose,
              onTap: () => _launchEmail('bugs@bookapp.com', subject: 'Bug Report'),
            ),
            _buildContactCard(
              icon: Icons.lightbulb_rounded,
              title: 'Feature Request',
              subtitle: 'Suggest new features',
              color: AppTheme.accentGold,
              onTap: () => _launchEmail('feedback@bookapp.com', subject: 'Feature Request'),
            ),
            const SizedBox(height: 32),
            // Quick Tips
            Text(
              'Quick Tips',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildTipCard(
              icon: Icons.swipe_rounded,
              title: 'Swipe to Navigate',
              description: 'Swipe left or right on snippet cards to quickly like or pass.',
              color: AppTheme.accentBlue,
            ),
            _buildTipCard(
              icon: Icons.search_rounded,
              title: 'Discover New Books',
              description: 'Use the Discover tab to explore snippets from different genres and authors.',
              color: AppTheme.accentTeal,
            ),
            _buildTipCard(
              icon: Icons.trending_up_rounded,
              title: 'Build Your Streak',
              description: 'Read daily to build your reading streak and earn achievements.',
              color: AppTheme.accentGold,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem({required String question, required String answer}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        boxShadow: AppTheme.softShadow,
      ),
      child: Theme(
        data: ThemeData(
          dividerColor: Colors.transparent,
          splashColor: AppTheme.accentTeal.withValues(alpha: 0.1),
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: Text(
            question,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
              color: AppTheme.textPrimary,
            ),
          ),
          children: [
            Text(
              answer,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        boxShadow: AppTheme.softShadow,
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: AppTheme.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
        trailing: Icon(Icons.arrow_forward_rounded, color: AppTheme.textMuted, size: 20),
      ),
    );
  }

  Widget _buildTipCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchEmail(String email, {String? subject}) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      query: subject != null ? 'subject=$subject' : null,
    );
    
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }
}
