import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _focusReminders = true;
  bool _streakReminders = true;
  bool _dailyGoalReminders = true;
  bool _roomMessages = true;
  bool _achievements = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(title: const Text('Focus Reminders'), subtitle: const Text('Remind you to start studying'), value: _focusReminders, onChanged: (v) => setState(() => _focusReminders = v), activeThumbColor: AppColors.primary),
          SwitchListTile(title: const Text('Streak Reminders'), subtitle: const Text('Don\'t break your streak!'), value: _streakReminders, onChanged: (v) => setState(() => _streakReminders = v), activeThumbColor: AppColors.primary),
          SwitchListTile(title: const Text('Daily Goal'), subtitle: const Text('Notify when goal is reached'), value: _dailyGoalReminders, onChanged: (v) => setState(() => _dailyGoalReminders = v), activeThumbColor: AppColors.primary),
          SwitchListTile(title: const Text('Room Messages'), subtitle: const Text('New messages in study rooms'), value: _roomMessages, onChanged: (v) => setState(() => _roomMessages = v), activeThumbColor: AppColors.primary),
          SwitchListTile(title: const Text('Achievements'), subtitle: const Text('When you unlock achievements'), value: _achievements, onChanged: (v) => setState(() => _achievements = v), activeThumbColor: AppColors.primary),
        ],
      ),
    );
  }
}
