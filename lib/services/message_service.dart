import '../database/database_helper.dart';

class Message {
  final int? id;
  final int sessionId;
  final int senderId;
  final int receiverId;
  final String content;
  final DateTime createdAt;
  final bool isRead;

  Message({
    this.id,
    required this.sessionId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.createdAt,
    this.isRead = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'is_read': isRead ? 1 : 0,
    };
  }

  factory Message.fromMap(Map<String, dynamic> map) {
    return Message(
      id: map['id'] as int?,
      sessionId: map['session_id'] as int,
      senderId: map['sender_id'] as int,
      receiverId: map['receiver_id'] as int,
      content: map['content'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      isRead: map['is_read'] == 1,
    );
  }
}

class ChatPreview {
  final int sessionId;
  final String otherUserName;
  final String? otherUserAvatar;
  final String subject;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;

  ChatPreview({
    required this.sessionId,
    required this.otherUserName,
    this.otherUserAvatar,
    required this.subject,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCount,
  });
}

class MessageService {
  static final MessageService instance = MessageService._init();

  MessageService._init();

  Future<int> sendMessage(Message message) async {
    final db = await DatabaseHelper.instance.database;
    return await db.insert('messages', message.toMap());
  }

  Future<List<Message>> getSessionMessages(int sessionId) async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.query(
      'messages',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'created_at ASC',
    );

    return results.map((map) => Message.fromMap(map)).toList();
  }

  Future<List<Message>> getUnreadMessages(int userId) async {
    final db = await DatabaseHelper.instance.database;

    final results = await db.query(
      'messages',
      where: 'receiver_id = ? AND is_read = 0',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    return results.map((map) => Message.fromMap(map)).toList();
  }

  Future<void> markAsRead(int messageId) async {
    final db = await DatabaseHelper.instance.database;

    await db.update(
      'messages',
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [messageId],
    );
  }

  Future<void> markSessionMessagesAsRead(int sessionId, int userId) async {
    final db = await DatabaseHelper.instance.database;

    await db.update(
      'messages',
      {'is_read': 1},
      where: 'session_id = ? AND receiver_id = ? AND is_read = 0',
      whereArgs: [sessionId, userId],
    );
  }

  Future<int> getUnreadCount(int userId) async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM messages WHERE receiver_id = ? AND is_read = 0',
      [userId],
    );

    return (result.first['count'] as int?) ?? 0;
  }
}
