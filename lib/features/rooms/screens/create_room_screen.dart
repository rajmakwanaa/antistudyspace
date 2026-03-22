import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/firebase_service.dart';
import '../providers/room_provider.dart';

class CreateRoomScreen extends ConsumerStatefulWidget {
  const CreateRoomScreen({super.key});

  @override
  ConsumerState<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends ConsumerState<CreateRoomScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPrivate = false;
  int _maxMembers = 20;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a room name')));
      return;
    }
    final uid = FirebaseService.instance.currentUid;
    if (uid == null) return;

    setState(() => _saving = true);
    try {
      final room = await ref.read(roomRepositoryProvider).createRoom(
            hostUid: uid,
            name: _nameController.text.trim(),
            description: _descController.text.trim(),
            isPrivate: _isPrivate,
            password: _isPrivate ? _passwordController.text.trim() : null,
            maxMembers: _maxMembers,
          );
      if (mounted) context.go('/rooms/${room.roomId}');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Create Room')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Room Name', prefixIcon: Icon(Icons.meeting_room_rounded))),
            const SizedBox(height: 16),
            TextFormField(controller: _descController, maxLines: 3, decoration: const InputDecoration(labelText: 'Description', prefixIcon: Icon(Icons.description_rounded))),
            const SizedBox(height: 16),
            SwitchListTile(title: const Text('Private Room'), subtitle: const Text('Require password to join'), value: _isPrivate, onChanged: (v) => setState(() => _isPrivate = v), activeThumbColor: AppColors.primary),
            if (_isPrivate) ...[
              const SizedBox(height: 12),
              TextFormField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Room Password', prefixIcon: Icon(Icons.lock_rounded))),
            ],
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Max Members', style: TextStyle(fontWeight: FontWeight.w500, color: AppColors.textPrimary)),
                Text('$_maxMembers', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
              ],
            ),
            Slider(value: _maxMembers.toDouble(), min: 2, max: 50, divisions: 24, onChanged: (v) => setState(() => _maxMembers = v.toInt()), activeColor: AppColors.primary),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _saving ? null : _create,
                child: _saving ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Create Room', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
