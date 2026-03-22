import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/firebase_service.dart';
import '../../../core/services/dynamic_links_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../providers/app_providers.dart';
import '../providers/room_provider.dart';
import 'package:share_plus/share_plus.dart';

class RoomDetailScreen extends ConsumerStatefulWidget {
  final String roomId;
  const RoomDetailScreen({super.key, required this.roomId});

  @override
  ConsumerState<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends ConsumerState<RoomDetailScreen> {
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    final uid = FirebaseService.instance.currentUid;
    final user = ref.read(currentUserProvider).valueOrNull;
    if (uid == null || user == null) return;

    ref.read(roomRepositoryProvider).sendMessage(
          roomId: widget.roomId,
          senderId: uid,
          senderName: user.name,
          text: text,
        );
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final roomAsync = ref.watch(roomDetailProvider(widget.roomId));
    final messagesAsync = ref.watch(roomMessagesProvider(widget.roomId));
    final uid = FirebaseService.instance.currentUid;

    return roomAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator(color: AppColors.primary))),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (room) {
        if (room == null) return const Scaffold(body: Center(child: Text('Room not found')));
        final isHost = room.hostUid == uid;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(room.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.copy_rounded),
                tooltip: 'Copy Join Code',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: room.joinCode));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Join code copied: ${room.joinCode}')),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.share_rounded),
                tooltip: 'Share Invite Link',
                onPressed: () async {
                  final link = await DynamicLinksService.generateRoomLink(room.joinCode);
                  if (context.mounted) {
                    await Share.share(
                      'Join my StudySpace room! Code: ${room.joinCode}\n$link',
                      subject: 'StudySpace Invite',
                    );
                  }
                },
              ),
              if (isHost)
                IconButton(
                  icon: const Icon(Icons.edit_rounded),
                  onPressed: () => context.push('/rooms/${widget.roomId}/edit'),
                ),
              PopupMenuButton(
                itemBuilder: (ctx) => [
                  if (!isHost)
                    PopupMenuItem(
                      child: const Text('Leave Room', style: TextStyle(color: AppColors.error)),
                      onTap: () async {
                        if (uid != null) {
                          await ref.read(roomRepositoryProvider).leaveRoom(roomId: widget.roomId, uid: uid);
                          if (context.mounted) context.go('/rooms');
                        }
                      },
                    ),
                  if (isHost)
                    PopupMenuItem(
                      child: const Text('Delete Room', style: TextStyle(color: AppColors.error)),
                      onTap: () async {
                        await ref.read(roomRepositoryProvider).deleteRoom(widget.roomId);
                        if (context.mounted) context.go('/rooms');
                      },
                    ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              // Room info
              GlassCard(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (room.description.isNotEmpty) ...[
                      Text(room.description, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(height: 8),
                    ],
                    Row(
                      children: [
                        Icon(room.isPrivate ? Icons.lock_rounded : Icons.public_rounded, size: 14, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text(room.isPrivate ? 'Private' : 'Public', style: const TextStyle(fontSize: 12, color: AppColors.textTertiary)),
                        const SizedBox(width: 16),
                        const Icon(Icons.people_rounded, size: 14, color: AppColors.textTertiary),
                        const SizedBox(width: 4),
                        Text('${room.memberCount}/${room.maxMembers}', style: const TextStyle(fontSize: 12, color: AppColors.textTertiary)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                          child: Text(room.joinCode, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: 2)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Chat messages
              Expanded(
                child: messagesAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                  error: (e, _) => Center(child: Text('Error: $e')),
                  data: (messages) {
                    if (messages.isEmpty) return const Center(child: Text('No messages yet', style: TextStyle(color: AppColors.textTertiary)));
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: messages.length,
                      reverse: false, // In a real app we might want to reverse it
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        final isMe = msg.senderId == uid;
                        
                        return Align(
                          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              gradient: isMe ? AppColors.primaryGradient : null,
                              color: isMe ? null : AppColors.surfaceLight,
                              boxShadow: [
                                if (isMe)
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                              ],
                              borderRadius: BorderRadius.circular(20).copyWith(
                                bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(20),
                                bottomLeft: isMe ? const Radius.circular(20) : const Radius.circular(4),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (!isMe) 
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      msg.senderName, 
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accent),
                                    ),
                                  ),
                                Text(
                                  msg.text, 
                                  style: TextStyle(
                                    color: isMe ? Colors.white : AppColors.textPrimary, 
                                    fontSize: 15,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    Helpers.formatRelativeTime(msg.createdAt), 
                                    style: TextStyle(
                                      fontSize: 10, 
                                      color: isMe ? Colors.white.withValues(alpha: 0.7) : AppColors.textTertiary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(duration: 300.ms).slideX(begin: isMe ? 0.05 : -0.05, duration: 300.ms),
                        );
                      },
                    );
                  },
                ),
              ),
              // Message input
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.glassBorder, width: 0.5)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'Type a message...',
                          filled: true,
                          fillColor: AppColors.surfaceLight,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _sendMessage,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                        child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
