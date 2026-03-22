import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:installed_apps/app_info.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../providers/app_providers.dart';

class BlockerScreen extends ConsumerStatefulWidget {
  const BlockerScreen({super.key});

  @override
  ConsumerState<BlockerScreen> createState() => _BlockerScreenState();
}

class _BlockerScreenState extends ConsumerState<BlockerScreen> {
  bool _blockerEnabled = false;
  bool _isLoading = true;
  List<AppInfo> _installedApps = [];
  Set<String> _blockedPackages = {};
  String _searchQuery = '';

  static const String keyBlockerEnabled = 'app_blocker_enabled';
  static const String keyBlockedPackages = 'app_blocker_packages';
  static const _channel =
      MethodChannel('com.example.antistudyspace/app_blocker');

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = ref.read(sharedPreferencesProvider);

    _blockerEnabled = prefs.getBool(keyBlockerEnabled) ?? false;
    final savedList = prefs.getStringList(keyBlockedPackages) ?? [];
    _blockedPackages = savedList.toSet();

    try {
      List<AppInfo> apps = await InstalledApps.getInstalledApps(
          excludeSystemApps: true, withIcon: true);
      apps.sort((a, b) => a.name.compareTo(b.name));

      setState(() {
        _installedApps = apps;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error fetching installed apps: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveToggle(bool enabled) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(keyBlockerEnabled, enabled);
    setState(() => _blockerEnabled = enabled);
    _syncToNative();
  }

  Future<void> _toggleAppUsage(String packageName, bool block) async {
    if (block) {
      _blockedPackages.add(packageName);
    } else {
      _blockedPackages.remove(packageName);
    }

    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setStringList(keyBlockedPackages, _blockedPackages.toList());
    setState(() {});

    if (_blockerEnabled) {
      _syncToNative();
    }
  }

  Future<void> _syncToNative() async {
    try {
      if (_blockerEnabled && _blockedPackages.isNotEmpty) {
        await _channel.invokeMethod(
            'startBlocking', {'packages': _blockedPackages.toList()});
      } else {
        await _channel.invokeMethod('stopBlocking');
      }
    } catch (e) {
      debugPrint('Failed to sync blocker to native: $e');
    }
  }

  Future<void> _openAccessibilitySettings() async {
    try {
      await _channel.invokeMethod('openAccessibilitySettings');
    } catch (e) {
      debugPrint('Could not open accessibility settings: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredApps = _searchQuery.isEmpty
        ? _installedApps
        : _installedApps
            .where((a) =>
                a.name.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.primary, AppColors.accent],
          ).createShader(bounds),
          child: const Text(
            'App Blocker',
            style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                // Permission Guidance Card - Step-by-step
                _PermissionGuideCard(
                  onOpenSettings: _openAccessibilitySettings,
                ).animate().fadeIn(duration: 300.ms),

                const SizedBox(height: 16),

                // Master toggle
                GlassCard(
                  borderColor: _blockerEnabled
                      ? AppColors.primary.withValues(alpha: 0.3)
                      : null,
                  gradient: _blockerEnabled
                      ? LinearGradient(
                          colors: [
                            AppColors.primary.withValues(alpha: 0.08),
                            Colors.transparent,
                          ],
                        )
                      : null,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: _blockerEnabled
                              ? const LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.accent
                                  ],
                                )
                              : null,
                          color: _blockerEnabled
                              ? null
                              : AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.shield_rounded,
                          color: _blockerEnabled
                              ? Colors.white
                              : AppColors.textTertiary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'App Blocker',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: _blockerEnabled
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              _blockerEnabled
                                  ? 'Active during focus sessions'
                                  : 'Disabled',
                              style: TextStyle(
                                fontSize: 12,
                                color: _blockerEnabled
                                    ? AppColors.success
                                    : AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _blockerEnabled,
                        onChanged: _saveToggle,
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 100.ms),

                const SizedBox(height: 16),

                // Blocked count badge
                if (_blockedPackages.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.error.withValues(alpha: 0.15)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: const Icon(Icons.block_rounded,
                              color: AppColors.error, size: 14),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${_blockedPackages.length} apps will be blocked during focus',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 150.ms),

                const SizedBox(height: 16),

                // Search
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLight,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.glassBorder),
                  ),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      hintText: 'Search apps...',
                      prefixIcon: Icon(Icons.search_rounded,
                          color: AppColors.textTertiary),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ).animate().fadeIn(delay: 200.ms),

                const SizedBox(height: 12),

                ...List.generate(filteredApps.length, (index) {
                  final app = filteredApps[index];
                  final packageName = app.packageName;
                  final isBlocked = _blockedPackages.contains(packageName);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: isBlocked
                          ? AppColors.error.withValues(alpha: 0.06)
                          : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: isBlocked
                              ? AppColors.error.withValues(alpha: 0.3)
                              : AppColors.glassBorder,
                          width: 0.5),
                    ),
                    child: CheckboxListTile(
                      value: isBlocked,
                      onChanged: (v) =>
                          _toggleAppUsage(packageName, v ?? false),
                      secondary: app.icon != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.memory(app.icon!,
                                  width: 40, height: 40),
                            )
                          : Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.android_rounded,
                                  size: 24, color: AppColors.textTertiary),
                            ),
                      title: Text(app.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: isBlocked
                                ? AppColors.error
                                : AppColors.textPrimary,
                          )),
                      subtitle: Text(packageName,
                          style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textTertiary)),
                      activeColor: AppColors.error,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ).animate().fadeIn(delay: (20 * index).ms);
                }),
              ],
            ),
    );
  }
}

// ─── Permission Guide Card ─────────────────────────────────
class _PermissionGuideCard extends StatefulWidget {
  final VoidCallback onOpenSettings;
  const _PermissionGuideCard({required this.onOpenSettings});

  @override
  State<_PermissionGuideCard> createState() => _PermissionGuideCardState();
}

class _PermissionGuideCardState extends State<_PermissionGuideCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderColor: AppColors.warning.withValues(alpha: 0.3),
      gradient: LinearGradient(
        colors: [
          AppColors.warning.withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.warning,
                        AppColors.warning.withValues(alpha: 0.7)
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.security_rounded,
                      color: Colors.white, size: 18),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Permissions Required',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              fontSize: 14)),
                      Text('Tap to see setup steps',
                          style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textTertiary)),
                    ],
                  ),
                ),
                AnimatedRotation(
                  turns: _expanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(Icons.expand_more_rounded,
                      color: AppColors.textTertiary),
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                _PermissionStep(
                  step: 1,
                  title: 'Enable Accessibility Service',
                  description:
                      'Go to Settings → Accessibility → StudySpace AI → Enable',
                  icon: Icons.accessibility_new_rounded,
                ),
                const SizedBox(height: 10),
                _PermissionStep(
                  step: 2,
                  title: 'Allow Display Over Apps',
                  description:
                      'Go to Settings → Apps → Special Access → Display Over Other Apps → StudySpace AI → Allow',
                  icon: Icons.layers_rounded,
                ),
                const SizedBox(height: 10),
                _PermissionStep(
                  step: 3,
                  title: 'Select Apps to Block',
                  description:
                      'Toggle the master switch above and check the apps you want blocked',
                  icon: Icons.checklist_rounded,
                ),
                const SizedBox(height: 14),
                GestureDetector(
                  onTap: widget.onOpenSettings,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.warning,
                          AppColors.warning.withValues(alpha: 0.8)
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.settings_rounded,
                            color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text('Open Accessibility Settings',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                                fontSize: 14)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }
}

class _PermissionStep extends StatelessWidget {
  final int step;
  final String title;
  final String description;
  final IconData icon;

  const _PermissionStep({
    required this.step,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              '$step',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: AppColors.warning,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: AppColors.textPrimary)),
                ],
              ),
              const SizedBox(height: 2),
              Text(description,
                  style: const TextStyle(
                      fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}
