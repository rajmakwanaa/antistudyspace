import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Privacy Policy', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            SizedBox(height: 8),
            Text('Last updated: March 2026', style: TextStyle(color: AppColors.textTertiary)),
            SizedBox(height: 24),
            Text('1. Data Collection', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            SizedBox(height: 8),
            Text('StudySpace AI collects the following data to provide and improve our services:\n\n• Account information (name, email)\n• Study session data (focus times, breaks, streaks)\n• App usage data for the blocker feature (only when enabled)\n• Device information for crash reporting\n\nAll data is stored securely in Firebase and is not shared with third parties.', style: TextStyle(color: AppColors.textSecondary, height: 1.6)),
            SizedBox(height: 16),
            Text('2. Data Usage', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            SizedBox(height: 8),
            Text('Your data is used to:\n\n• Provide personalized study analytics\n• Track achievements and leaderboard rankings\n• Generate AI coaching suggestions\n• Improve app performance and features', style: TextStyle(color: AppColors.textSecondary, height: 1.6)),
            SizedBox(height: 16),
            Text('3. Data Security', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            SizedBox(height: 8),
            Text('We use industry-standard security practices including Firebase Authentication, encrypted data transmission, and secure cloud storage to protect your data.', style: TextStyle(color: AppColors.textSecondary, height: 1.6)),
            SizedBox(height: 16),
            Text('4. Contact', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            SizedBox(height: 8),
            Text('For privacy-related questions, contact us at privacy@studyspace.ai', style: TextStyle(color: AppColors.textSecondary, height: 1.6)),
          ],
        ),
      ),
    );
  }
}
