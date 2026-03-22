import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../providers/app_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.primary, AppColors.accent],
          ).createShader(bounds),
          child: const Text('Settings',
              style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SettingsSection(
            title: 'PREFERENCES',
            delay: 0,
            children: [
              _SettingsTile(
                icon: Icons.notifications_rounded,
                title: 'Notifications',
                iconColor: AppColors.primary,
                onTap: () => context.push('/settings/notifications'),
              ),
              _SettingsTile(
                icon: Icons.light_mode_rounded,
                title: 'Theme',
                iconColor: AppColors.xpGold,
                trailing: Switch(
                  value: themeMode == ThemeMode.light,
                  onChanged: (_) => ref.read(themeModeProvider.notifier).toggleTheme(),
                  activeThumbColor: AppColors.xpGold,
                ),
                onTap: () => ref.read(themeModeProvider.notifier).toggleTheme(),
              ),
              _SettingsTile(
                icon: Icons.music_note_rounded,
                title: 'Focus Sounds',
                iconColor: AppColors.accent,
                onTap: () => context.push('/sounds'),
              ),
              _SettingsTile(
                icon: Icons.language_rounded,
                title: 'Language',
                iconColor: AppColors.primary,
                trailing: Text(
                  ref.watch(localeProvider).languageCode.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onTap: () => _showLanguagePicker(context, ref),
              ),
              _SettingsTile(
                icon: Icons.lock_rounded,
                title: 'Strict Mode PIN',
                iconColor: AppColors.error,
                onTap: () => context.push('/settings/strict-pin'),
              ),
              _SettingsTile(
                icon: Icons.block_rounded,
                title: 'App Blocker',
                iconColor: AppColors.warning,
                onTap: () => context.push('/blocker'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SettingsSection(
            title: 'APP',
            delay: 100,
            children: [
              _SettingsTile(
                icon: Icons.security_rounded,
                title: 'Permissions',
                iconColor: AppColors.success,
                onTap: () => context.push('/settings/permissions'),
              ),
              _SettingsTile(
                icon: Icons.psychology_rounded,
                title: 'AI Coach',
                iconColor: const Color(0xFF00BCD4),
                onTap: () => context.push('/ai-coach'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SettingsSection(
            title: 'LEGAL',
            delay: 200,
            children: [
              _SettingsTile(
                icon: Icons.privacy_tip_rounded,
                title: 'Privacy Policy',
                iconColor: AppColors.textTertiary,
                onTap: () => context.push('/settings/privacy'),
              ),
              _SettingsTile(
                icon: Icons.description_rounded,
                title: 'Terms of Service',
                iconColor: AppColors.textTertiary,
                onTap: () => context.push('/settings/terms'),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Sign Out Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton.icon(
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppColors.surface,
                    title: const Text('Sign Out?',
                        style: TextStyle(color: AppColors.textPrimary)),
                    content: const Text(
                      'Are you sure you want to sign out?',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Sign Out',
                            style: TextStyle(color: AppColors.error)),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await ref.read(authNotifierProvider.notifier).signOut();
                  if (context.mounted) context.go('/auth/login');
                }
              },
              icon: const Icon(Icons.logout_rounded, color: AppColors.error),
              label: const Text('Sign Out',
                  style: TextStyle(
                      color: AppColors.error, fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                    color: AppColors.error.withValues(alpha: 0.3)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ).animate().fadeIn(delay: 400.ms),
          const SizedBox(height: 20),
          // Version
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'StudySpace AI v1.0.0',
                style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
              ),
            ),
          ).animate().fadeIn(delay: 500.ms),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Select Language',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              _LanguageOption(
                title: 'English',
                localeCode: 'en',
                current: ref.read(localeProvider).languageCode,
                onTap: () {
                  ref.read(localeProvider.notifier).setLocale(const Locale('en'));
                  Navigator.pop(ctx);
                },
              ),
              _LanguageOption(
                title: 'Español (Spanish)',
                localeCode: 'es',
                current: ref.read(localeProvider).languageCode,
                onTap: () {
                  ref.read(localeProvider.notifier).setLocale(const Locale('es'));
                  Navigator.pop(ctx);
                },
              ),
              _LanguageOption(
                title: 'हिन्दी (Hindi)',
                localeCode: 'hi',
                current: ref.read(localeProvider).languageCode,
                onTap: () {
                  ref.read(localeProvider.notifier).setLocale(const Locale('hi'));
                  Navigator.pop(ctx);
                },
              ),
              _LanguageOption(
                title: '한국어 (Korean)',
                localeCode: 'ko',
                current: ref.read(localeProvider).languageCode,
                onTap: () {
                  ref.read(localeProvider.notifier).setLocale(const Locale('ko'));
                  Navigator.pop(ctx);
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String title;
  final String localeCode;
  final String current;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.title,
    required this.localeCode,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = localeCode == current;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : Colors.transparent,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle_rounded, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final int delay;

  const _SettingsSection({
    required this.title,
    required this.children,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textTertiary,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: AppColors.glassBorder, width: 0.5),
          ),
          child: Column(
            children: List.generate(children.length, (i) {
              return Column(
                children: [
                  children[i],
                  if (i < children.length - 1)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(
                        height: 0.5,
                        color: AppColors.glassBorder.withValues(alpha: 0.5),
                      ),
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    ).animate().fadeIn(delay: delay.ms).slideY(begin: 0.05);
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color iconColor;
  final VoidCallback onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.iconColor,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded,
          size: 20, color: AppColors.textTertiary),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
    );
  }
}
