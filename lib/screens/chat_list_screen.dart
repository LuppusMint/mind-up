import 'dart:io';
import 'package:flutter/material.dart';
import '../models/session_model.dart';
import '../models/user_model.dart';
import '../services/message_service.dart';
import '../services/session_service.dart';
import '../services/user_service.dart';
import '../themes/app_theme.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  List<Session> _sessionsWithMessages = [];
  Map<int, Message> _lastMessages = {};
  Map<int, int> _unreadCounts = {};
  bool _isLoading = true;
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = UserService.instance.currentUser;
    _loadChats();
  }

  Future<void> _loadChats() async {
    if (_currentUser == null) return;

    // Get all sessions
    final upcoming = await SessionService.instance.getUpcomingSessions(
      _currentUser!.id!,
      true,
    );
    final history = await SessionService.instance.getSessionHistory(
      _currentUser!.id!,
      true,
    );

    final allSessions = [...upcoming, ...history];

    // For each session, get the last message and unread count
    final Map<int, Message> lastMessages = {};
    final Map<int, int> unreadCounts = {};

    for (var session in allSessions) {
      final messages = await MessageService.instance.getSessionMessages(
        session.id!,
      );
      if (messages.isNotEmpty) {
        lastMessages[session.id!] = messages.last;

        // Count unread messages
        final unread = messages
            .where((m) => m.receiverId == _currentUser!.id && !m.isRead)
            .length;
        if (unread > 0) {
          unreadCounts[session.id!] = unread;
        }
      }
    }

    // Sort sessions by last message time (most recent first)
    allSessions.sort((a, b) {
      final msgA = lastMessages[a.id!];
      final msgB = lastMessages[b.id!];
      if (msgA == null && msgB == null) return 0;
      if (msgA == null) return 1;
      if (msgB == null) return -1;
      return msgB.createdAt.compareTo(msgA.createdAt);
    });

    setState(() {
      _sessionsWithMessages = allSessions;
      _lastMessages = lastMessages;
      _unreadCounts = unreadCounts;
      _isLoading = false;
    });
  }

  Future<User?> _getOtherUser(Session session) async {
    if (_currentUser == null) return null;

    // Si el usuario actual es el estudiante, obtener el tutor
    // Si el usuario actual es el tutor, obtener el estudiante
    final otherUserId = _currentUser!.id == session.studentId
        ? session.tutorId
        : session.studentId;

    return await UserService.instance.getUserById(otherUserId);
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) {
      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }
    if (messageDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    }
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadChats,
            child: _sessionsWithMessages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 80,
                          color: AppTheme.mediumGray,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'No messages yet',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Start chatting with your tutors',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.mediumGray,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _sessionsWithMessages.length,
                    itemBuilder: (context, index) {
                      final session = _sessionsWithMessages[index];
                      final lastMessage = _lastMessages[session.id!];
                      final unreadCount = _unreadCounts[session.id!] ?? 0;

                      return FutureBuilder<User?>(
                        future: _getOtherUser(session),
                        builder: (context, snapshot) {
                          final otherUser = snapshot.data;

                          return _buildChatTile(
                            session: session,
                            otherUser: otherUser,
                            lastMessage: lastMessage,
                            unreadCount: unreadCount,
                          );
                        },
                      );
                    },
                  ),
          );
  }

  Widget _buildChatTile({
    required Session session,
    required User? otherUser,
    required Message? lastMessage,
    required int unreadCount,
  }) {
    final otherUserName = otherUser?.fullName ?? 'Unknown';
    final avatarPath = otherUser?.avatarPath;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatScreen(
              session: session,
              otherUserName: otherUserName,
              otherUserAvatar: avatarPath,
            ),
          ),
        ).then((_) => _loadChats());
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 5),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar
            Stack(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppTheme.mediumGray.withValues(alpha: 77),
                    shape: BoxShape.circle,
                    image: avatarPath != null
                        ? DecorationImage(
                            image: FileImage(File(avatarPath)),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: avatarPath == null
                      ? Center(
                          child: Text(
                            otherUserName.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkGray,
                            ),
                          ),
                        )
                      : null,
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppTheme.yellow,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.white, width: 2),
                      ),
                      child: Center(
                        child: Text(
                          unreadCount > 9 ? '9+' : '$unreadCount',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            // Chat Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          otherUserName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: unreadCount > 0
                                ? FontWeight.bold
                                : FontWeight.w600,
                            color: AppTheme.darkNavy,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (lastMessage != null)
                        Text(
                          _formatTime(lastMessage.createdAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: unreadCount > 0
                                ? AppTheme.yellow
                                : AppTheme.mediumGray,
                            fontWeight: unreadCount > 0
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.yellow.withValues(alpha: 30),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          session.subject,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (lastMessage != null)
                    Text(
                      lastMessage.content,
                      style: TextStyle(
                        fontSize: 14,
                        color: unreadCount > 0
                            ? AppTheme.darkNavy
                            : AppTheme.mediumGray,
                        fontWeight: unreadCount > 0
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  else
                    Text(
                      'No messages yet',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.mediumGray,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                ],
              ),
            ),
            // Arrow
            Icon(Icons.arrow_forward_ios, size: 16, color: AppTheme.mediumGray),
          ],
        ),
      ),
    );
  }
}
