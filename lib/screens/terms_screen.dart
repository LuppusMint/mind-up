import 'package:flutter/material.dart';
import '../themes/app_theme.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.darkNavy,
        title: const Text(
          'Terms & Conditions',
          style: TextStyle(color: AppTheme.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppTheme.white),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Peer Tutor Agreement',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkNavy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Last updated: October 2024',
                style: TextStyle(fontSize: 14, color: AppTheme.mediumGray),
              ),
              const SizedBox(height: 24),
              _buildSection(
                '1. Introduction',
                'Welcome to our Peer Tutoring Platform. By accessing or using our services, you agree to be bound by these Terms and Conditions. Please read them carefully before using the platform.',
              ),
              _buildSection(
                '2. Eligibility',
                'To use our platform, you must:\n\n• Be currently enrolled as a student at a verified university\n• Be at least 18 years old or have parental consent\n• Provide accurate and complete information during registration\n• Maintain a valid university email address',
              ),
              _buildSection(
                '3. User Responsibilities',
                'As a user of this platform, you agree to:\n\n• Maintain respectful and professional communication\n• Honor scheduled tutoring sessions or provide 24-hour notice for cancellations\n• Not share personal contact information until a session is confirmed\n• Report any inappropriate behavior or violations\n• Use the platform solely for educational purposes',
              ),
              _buildSection(
                '4. Tutor Requirements',
                'Peer tutors must:\n\n• Have completed the subject course with a grade of B or higher\n• Upload unofficial transcripts for verification\n• Maintain a minimum 4.0 rating to remain active\n• Complete tutoring sessions as scheduled\n• Provide accurate information about their expertise',
              ),
              _buildSection(
                '5. Payment & Compensation',
                '• Tutors set their own hourly rates (minimum \$15/hr)\n• Platform fee: 10% of each completed session\n• Payments processed within 3-5 business days\n• Students must have sufficient credits before booking\n• Refunds available up to 24 hours before scheduled session',
              ),
              _buildSection(
                '6. Code of Conduct',
                'All users must adhere to:\n\n• University academic integrity policies\n• Anti-discrimination and harassment policies\n• Confidentiality of shared academic materials\n• Prohibition of academic dishonesty or cheating assistance',
              ),
              _buildSection(
                '7. Privacy & Data',
                'We collect and store:\n\n• Basic profile information\n• Session history and ratings\n• Payment information (securely encrypted)\n• Academic records (for tutor verification only)\n\nYour data is protected and never sold to third parties.',
              ),
              _buildSection(
                '8. Termination',
                'We reserve the right to suspend or terminate accounts for:\n\n• Violation of these terms\n• Inappropriate behavior\n• Academic dishonesty\n• Fraudulent activity\n• Low ratings or consistent negative feedback',
              ),
              _buildSection(
                '9. Liability',
                'The platform is not liable for:\n\n• Academic outcomes or grades\n• Disputes between users\n• Technical issues beyond our control\n• Content shared during tutoring sessions',
              ),
              _buildSection(
                '10. Contact',
                'For questions or concerns about these terms, contact us at:\n\nsupport@peertutor.edu',
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.yellow,
                    foregroundColor: AppTheme.darkNavy,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'I Accept',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.darkNavy,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: TextStyle(fontSize: 14, color: AppTheme.darkGray, height: 1.6),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
