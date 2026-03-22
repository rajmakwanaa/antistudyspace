import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Terms of Service')),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Terms of Service', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            SizedBox(height: 8),
            Text('Last updated: March 2026', style: TextStyle(color: AppColors.textTertiary)),
            SizedBox(height: 24),
            Text('1. Acceptance', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            SizedBox(height: 8),
            Text('By using StudySpace AI, you agree to these terms. If you do not agree, please do not use the app.', style: TextStyle(color: AppColors.textSecondary, height: 1.6)),
            SizedBox(height: 16),
            Text('2. User Conduct', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            SizedBox(height: 8),
            Text('You agree to:\n\n• Use the app for its intended purpose\n• Not abuse the study rooms or chat features\n• Not attempt to manipulate leaderboard rankings\n• Respect other users\' privacy', style: TextStyle(color: AppColors.textSecondary, height: 1.6)),
            SizedBox(height: 16),
            Text('3. Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            SizedBox(height: 8),
            Text('You are responsible for maintaining the security of your account. StudySpace AI reserves the right to suspend accounts that violate these terms.', style: TextStyle(color: AppColors.textSecondary, height: 1.6)),
            SizedBox(height: 16),
            Text('4. Disclaimer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            SizedBox(height: 8),
            Text('StudySpace AI is provided "as is". We do not guarantee uninterrupted service or specific study outcomes.', style: TextStyle(color: AppColors.textSecondary, height: 1.6)),
          ],
        ),
      ),
    );
  }
}
