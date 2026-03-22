import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/firebase_service.dart';
import '../providers/template_provider.dart';

class EditTemplateScreen extends ConsumerStatefulWidget {
  final String templateId;
  const EditTemplateScreen({super.key, required this.templateId});

  @override
  ConsumerState<EditTemplateScreen> createState() => _EditTemplateScreenState();
}

class _EditTemplateScreenState extends ConsumerState<EditTemplateScreen> {
  final _nameController = TextEditingController();
  int _focusDuration = 25;
  int _shortBreak = 5;
  int _longBreak = 15;
  bool _strictMode = false;
  String _sound = 'none';
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _loadTemplate() {
    final templatesAsync = ref.read(templatesProvider);
    templatesAsync.whenData((templates) {
      final t = templates.where((t) => t.templateId == widget.templateId).firstOrNull;
      if (t != null && !_loaded) {
        _nameController.text = t.name;
        setState(() {
          _focusDuration = t.focusDuration;
          _shortBreak = t.shortBreakDuration;
          _longBreak = t.longBreakDuration;
          _strictMode = t.strictMode;
          _sound = t.sound;
          _loaded = true;
        });
      }
    });
  }

  Future<void> _save() async {
    final uid = FirebaseService.instance.currentUid;
    if (uid == null) return;

    setState(() => _saving = true);
    try {
      await ref.read(templateRepositoryProvider).updateTemplate(
            uid: uid,
            templateId: widget.templateId,
            data: {
              'name': _nameController.text.trim(),
              'focusDuration': _focusDuration,
              'shortBreakDuration': _shortBreak,
              'longBreakDuration': _longBreak,
              'strictMode': _strictMode,
              'sound': _sound,
              'updatedAt': Timestamp.fromDate(DateTime.now()),
            },
          );
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final uid = FirebaseService.instance.currentUid;
    if (uid == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Template?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(templateRepositoryProvider).deleteTemplate(
            uid: uid,
            templateId: widget.templateId,
          );
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    _loadTemplate();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Edit Template'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
            onPressed: _delete,
          ),
          TextButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Template Name',
                prefixIcon: Icon(Icons.label_rounded),
              ),
            ),
            const SizedBox(height: 20),
            _buildSlider('Focus Duration', _focusDuration, 5, 120, AppColors.primary,
                (v) => setState(() => _focusDuration = v)),
            _buildSlider('Short Break', _shortBreak, 1, 30, AppColors.success,
                (v) => setState(() => _shortBreak = v)),
            _buildSlider('Long Break', _longBreak, 1, 30, AppColors.accent,
                (v) => setState(() => _longBreak = v)),
            SwitchListTile(
              title: const Text('Strict Mode'),
              value: _strictMode,
              onChanged: (v) => setState(() => _strictMode = v),
              activeThumbColor: AppColors.primary,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _sound,
              decoration: const InputDecoration(
                labelText: 'Ambient Sound',
                prefixIcon: Icon(Icons.music_note_rounded),
              ),
              items: AppConstants.availableSounds
                  .map((s) => DropdownMenuItem(
                        value: s['id'],
                        child: Text('${s['icon']} ${s['name']}'),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _sound = v ?? 'none'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlider(String label, int value, int min, int max, Color color,
      ValueChanged<int> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
              Text('$value min', style: TextStyle(fontWeight: FontWeight.w700, color: color)),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: color,
              thumbColor: color,
              inactiveTrackColor: color.withValues(alpha: 0.2),
            ),
            child: Slider(
              value: value.toDouble(),
              min: min.toDouble(),
              max: max.toDouble(),
              divisions: (max - min) ~/ (max > 30 ? 5 : 1),
              onChanged: (v) => onChanged(v.toInt()),
            ),
          ),
        ],
      ),
    );
  }
}
