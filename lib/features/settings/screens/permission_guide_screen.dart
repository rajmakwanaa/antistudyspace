import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';

class PermissionGuideScreen extends StatefulWidget {
  const PermissionGuideScreen({super.key});

  @override
  State<PermissionGuideScreen> createState() => _PermissionGuideScreenState();
}

class _PermissionGuideScreenState extends State<PermissionGuideScreen>
    with WidgetsBindingObserver {
  Map<String, bool> _permissionStatus = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Re-check permissions when user returns from settings
      _checkPermissions();
    }
  }

  Future<void> _checkPermissions() async {
    setState(() => _loading = true);
    try {
      final notification = await Permission.notification.status;
      final camera = await Permission.camera.status;
      final photos = await Permission.photos.status;

      if (mounted) {
        setState(() {
          _permissionStatus = {
            'notification': notification.isGranted,
            'camera': camera.isGranted,
            'photos': photos.isGranted,
            // These require manual check in settings
            'accessibility': false,
            'overlay': false,
            'usage': false,
          };
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  int get _grantedCount =>
      _permissionStatus.values.where((v) => v).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Permissions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _checkPermissions,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status Overview Card
                  GlassCard(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.15),
                        AppColors.accent.withValues(alpha: 0.05),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.shield_rounded,
                                  color: Colors.white, size: 28),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Permission Status',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '$_grantedCount of ${_permissionStatus.length} granted',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: _permissionStatus.isEmpty
                                ? 0
                                : _grantedCount / _permissionStatus.length,
                            backgroundColor: AppColors.surfaceLight,
                            valueColor: AlwaysStoppedAnimation(
                              _grantedCount == _permissionStatus.length
                                  ? AppColors.success
                                  : AppColors.primary,
                            ),
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05),
                  const SizedBox(height: 8),

                  // Info Text
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Grant these permissions for the best experience. Tap each card for step-by-step instructions.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),

                  // Permission Cards
                  _PermissionTile(
                    icon: Icons.notifications_rounded,
                    title: 'Notifications',
                    description: 'Focus reminders, streak alerts & achievements',
                    isGranted: _permissionStatus['notification'] ?? false,
                    howToEnable: '1. Tap "Grant" below\n2. Select "Allow" in the system popup\n3. Done! You\'ll receive study reminders',
                    onGrant: () async {
                      await Permission.notification.request();
                      _checkPermissions();
                    },
                    index: 0,
                  ),
                  _PermissionTile(
                    icon: Icons.camera_alt_rounded,
                    title: 'Camera',
                    description: 'Take or update your profile photo',
                    isGranted: _permissionStatus['camera'] ?? false,
                    howToEnable: '1. Tap "Grant" below\n2. Select "While using the app" or "Allow"\n3. You can now take profile photos!',
                    onGrant: () async {
                      await Permission.camera.request();
                      _checkPermissions();
                    },
                    index: 1,
                  ),
                  _PermissionTile(
                    icon: Icons.photo_library_rounded,
                    title: 'Photo Gallery',
                    description: 'Choose a profile photo from your gallery',
                    isGranted: _permissionStatus['photos'] ?? false,
                    howToEnable: '1. Tap "Grant" below\n2. Select "Allow" or "Allow access to all photos"\n3. Pick your best study pic!',
                    onGrant: () async {
                      await Permission.photos.request();
                      _checkPermissions();
                    },
                    index: 2,
                  ),
                  _PermissionTile(
                    icon: Icons.accessibility_new_rounded,
                    title: 'Accessibility Service',
                    description: 'Required for blocking distracting apps during focus',
                    isGranted: _permissionStatus['accessibility'] ?? false,
                    howToEnable: '1. Tap "Open Settings" below\n2. Go to Accessibility → Installed services\n3. Find "StudySpace AI" and enable it\n4. Confirm in the popup dialog',
                    isManual: true,
                    onGrant: () async {
                      openAppSettings();
                    },
                    index: 3,
                  ),
                  _PermissionTile(
                    icon: Icons.picture_in_picture_rounded,
                    title: 'Display Over Other Apps',
                    description: 'Shows blocker overlay on restricted apps',
                    isGranted: _permissionStatus['overlay'] ?? false,
                    howToEnable: '1. Tap "Open Settings" below\n2. Go to Settings → Apps → Special access\n3. Select "Display over other apps"\n4. Find "StudySpace AI" and enable it',
                    isManual: true,
                    onGrant: () async {
                      openAppSettings();
                    },
                    index: 4,
                  ),
                  _PermissionTile(
                    icon: Icons.app_blocking_rounded,
                    title: 'Usage Access',
                    description: 'Detects which apps are running for blocking',
                    isGranted: _permissionStatus['usage'] ?? false,
                    howToEnable: '1. Tap "Open Settings" below\n2. Go to Settings → Apps → Special access\n3. Select "Usage access"\n4. Find "StudySpace AI" and enable it',
                    isManual: true,
                    onGrant: () async {
                      openAppSettings();
                    },
                    index: 5,
                  ),
                  const SizedBox(height: 24),

                  // Bottom tip
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.info.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.info.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.lightbulb_rounded,
                            color: AppColors.info.withValues(alpha: 0.8),
                            size: 20),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'You can change these permissions anytime from your phone\'s Settings → Apps → StudySpace AI → Permissions',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 600.ms),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}

class _PermissionTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool isGranted;
  final String howToEnable;
  final bool isManual;
  final VoidCallback onGrant;
  final int index;

  const _PermissionTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.isGranted,
    required this.howToEnable,
    this.isManual = false,
    required this.onGrant,
    required this.index,
  });

  @override
  State<_PermissionTile> createState() => _PermissionTileState();
}

class _PermissionTileState extends State<_PermissionTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final statusColor = widget.isGranted ? AppColors.success : AppColors.warning;
    final statusIcon = widget.isGranted
        ? Icons.check_circle_rounded
        : Icons.error_outline_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: widget.isGranted
            ? AppColors.success.withValues(alpha: 0.05)
            : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.isGranted
              ? AppColors.success.withValues(alpha: 0.2)
              : AppColors.glassBorder,
          width: widget.isGranted ? 1 : 0.5,
        ),
      ),
      child: Column(
        children: [
          // Header
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(widget.icon, color: statusColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              widget.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(statusIcon, size: 16, color: statusColor),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.description,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.expand_more_rounded,
                      color: AppColors.textTertiary,
                      size: 22,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Expandable section
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Container(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.background.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline_rounded,
                                size: 14, color: AppColors.accent),
                            const SizedBox(width: 6),
                            const Text(
                              'How to enable:',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.accent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.howToEnable,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (!widget.isGranted)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: widget.onGrant,
                        icon: Icon(
                          widget.isManual
                              ? Icons.settings_rounded
                              : Icons.check_rounded,
                          size: 18,
                        ),
                        label: Text(
                          widget.isManual ? 'Open Settings' : 'Grant Permission',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  if (widget.isGranted)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle,
                              color: AppColors.success, size: 18),
                          const SizedBox(width: 8),
                          const Text(
                            'Permission Granted ✨',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
          ),
        ],
      ),
    ).animate().fadeIn(delay: (80 * widget.index).ms).slideX(begin: 0.05);
  }
}
