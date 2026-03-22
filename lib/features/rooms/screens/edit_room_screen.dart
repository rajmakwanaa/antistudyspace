import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/room_provider.dart';

class EditRoomScreen extends ConsumerStatefulWidget {
  final String roomId;
  const EditRoomScreen({super.key, required this.roomId});

  @override
  ConsumerState<EditRoomScreen> createState() => _EditRoomScreenState();
}

class _EditRoomScreenState extends ConsumerState<EditRoomScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  bool _loaded = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roomAsync = ref.watch(roomDetailProvider(widget.roomId));

    return roomAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (room) {
        if (room != null && !_loaded) {
          _nameController.text = room.name;
          _descController.text = room.description;
          _loaded = true;
        }
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Edit Room'),
            actions: [
              TextButton(
                onPressed: _saving ? null : () async {
                  setState(() => _saving = true);
                  await ref.read(roomRepositoryProvider).updateRoom(
                    roomId: widget.roomId,
                    data: {
                      'name': _nameController.text.trim(),
                      'description': _descController.text.trim(),
                      'updatedAt': Timestamp.fromDate(DateTime.now()),
                    },
                  );
                  if (context.mounted) context.pop();
                },
                child: const Text('Save'),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Room Name')),
                const SizedBox(height: 16),
                TextFormField(controller: _descController, maxLines: 3, decoration: const InputDecoration(labelText: 'Description')),
              ],
            ),
          ),
        );
      },
    );
  }
}
