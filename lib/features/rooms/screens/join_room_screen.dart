import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/firebase_service.dart';
import '../providers/room_provider.dart';

class JoinRoomScreen extends ConsumerStatefulWidget {
  const JoinRoomScreen({super.key});

  @override
  ConsumerState<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends ConsumerState<JoinRoomScreen> {
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;
  String? _error;
  bool _needsPassword = false;
  String? _foundRoomId;

  @override
  void dispose() {
    _codeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _findRoom() async {
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) return;

    setState(() { _loading = true; _error = null; });
    try {
      final room = await ref.read(roomRepositoryProvider).findRoomByJoinCode(code);
      if (room == null) {
        setState(() { _error = 'Room not found'; _loading = false; });
        return;
      }
      if (room.isFull) {
        setState(() { _error = 'Room is full'; _loading = false; });
        return;
      }
      if (room.isPrivate) {
        setState(() { _needsPassword = true; _foundRoomId = room.roomId; _loading = false; });
        return;
      }
      // Join directly
      final uid = FirebaseService.instance.currentUid;
      if (uid != null) {
        await ref.read(roomRepositoryProvider).joinRoom(roomId: room.roomId, uid: uid);
        if (mounted) context.go('/rooms/${room.roomId}');
      }
    } catch (e) {
      setState(() { _error = e.toString(); });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _joinWithPassword() async {
    // Note: In production, password verification should be done server-side
    final uid = FirebaseService.instance.currentUid;
    if (uid != null && _foundRoomId != null) {
      setState(() => _loading = true);
      await ref.read(roomRepositoryProvider).joinRoom(roomId: _foundRoomId!, uid: uid);
      if (mounted) context.go('/rooms/$_foundRoomId');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Join Room')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Enter Join Code', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            const Text('Ask the room host for a 6-character join code', style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            TextFormField(
              controller: _codeController,
              textCapitalization: TextCapitalization.characters,
              maxLength: 6,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: 8),
              textAlign: TextAlign.center,
              decoration: const InputDecoration(counterText: '', hintText: 'ABC123'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: const TextStyle(color: AppColors.error)),
            ],
            if (_needsPassword) ...[
              const SizedBox(height: 16),
              TextFormField(controller: _passwordController, obscureText: true, decoration: const InputDecoration(labelText: 'Room Password', prefixIcon: Icon(Icons.lock_rounded))),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : (_needsPassword ? _joinWithPassword : _findRoom),
                child: _loading
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(_needsPassword ? 'Join Room' : 'Find Room', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
