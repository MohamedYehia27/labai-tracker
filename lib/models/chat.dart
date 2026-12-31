import 'package:cloud_firestore/cloud_firestore.dart';

enum ChatStatus { open, resolved }

/// F12: the conversation of one student with the staff.
/// Firestore `chats/{studentUid}`.
class Chat {
  const Chat({
    required this.studentUid,
    required this.studentName,
    this.lastMessageAt,
    this.lastMessageText = '',
    this.unreadByStaff = 0,
    this.unreadByStudent = 0,
    this.status = ChatStatus.open,
  });

  final String studentUid;
  final String studentName;
  final DateTime? lastMessageAt;
  final String lastMessageText;
  final int unreadByStaff;
  final int unreadByStudent;
  final ChatStatus status;

  bool get isResolved => status == ChatStatus.resolved;

  factory Chat.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    final at = d['lastMessageAt'];
    return Chat(
      studentUid: doc.id,
      studentName: d['studentName'] as String? ?? '',
      lastMessageAt: at is Timestamp ? at.toDate() : null,
      lastMessageText: d['lastMessageText'] as String? ?? '',
      unreadByStaff: (d['unreadByStaff'] as num?)?.toInt() ?? 0,
      unreadByStudent: (d['unreadByStudent'] as num?)?.toInt() ?? 0,
      status: d['status'] == 'resolved' ? ChatStatus.resolved : ChatStatus.open,
    );
  }
}

/// One message. Firestore `chats/{studentUid}/messages/{id}`. Messages are
/// never edited or deleted.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.senderUid,
    required this.senderName,
    required this.senderRole,
    this.reservationId,
    this.createdAt,
  });

  final String id;
  final String text;
  final String senderUid;
  final String senderName;

  /// `student`, `staff` or `admin`.
  final String senderRole;

  /// A booking of the student that the message is about (optional).
  final String? reservationId;

  /// Null for a moment, while the server time is still being written.
  final DateTime? createdAt;

  bool get fromStudent => senderRole == 'student';

  factory ChatMessage.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const <String, dynamic>{};
    final at = d['createdAt'];
    return ChatMessage(
      id: doc.id,
      text: d['text'] as String? ?? '',
      senderUid: d['senderUid'] as String? ?? '',
      senderName: d['senderName'] as String? ?? '',
      senderRole: d['senderRole'] as String? ?? 'student',
      reservationId: d['reservationId'] as String?,
      createdAt: at is Timestamp ? at.toDate() : null,
    );
  }
}
