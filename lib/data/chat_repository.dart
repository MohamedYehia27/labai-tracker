import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/chat_rules.dart';
import '../models/app_user.dart';
import '../models/chat.dart';

class ChatTextException implements Exception {
  ChatTextException(this.problem);

  final ChatTextProblem problem;

  @override
  String toString() => problem.name;
}

/// F12: chat between a student and the staff.
/// The summary (`chats/{uid}`) and the message are always written in ONE
/// batch; firestore.rules check them together. Messages are never changed.
class ChatRepository {
  ChatRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _chat(String uid) =>
      _db.collection('chats').doc(uid);

  /// One chat, live (null until the student writes the first message).
  Stream<Chat?> watchChat(String studentUid) => _chat(studentUid)
      .snapshots()
      .map((d) => d.exists ? Chat.fromDoc(d) : null);

  /// The messages of one chat, oldest first.
  Stream<List<ChatMessage>> watchMessages(String studentUid) => _chat(studentUid)
      .collection('messages')
      .orderBy('createdAt')
      .snapshots()
      .map((s) => s.docs.map(ChatMessage.fromDoc).toList());

  /// F12-4 (staff): every chat, newest message first. Filtered by status on
  /// the client, so no composite index is needed.
  Stream<List<Chat>> watchInbox() => _db
      .collection('chats')
      .orderBy('lastMessageAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(Chat.fromDoc).toList());

  /// Sends a message into the chat of [studentUid]. A student writes in their
  /// own chat (the first message creates it); staff and admins answer.
  Future<void> send({
    required AppUser sender,
    required String studentUid,
    required String text,
    String? reservationId,
  }) async {
    final problem = ChatRules.validate(text);
    if (problem != null) throw ChatTextException(problem);
    final clean = text.trim();
    final chat = _chat(studentUid);
    final batch = _db.batch();
    if (!sender.isStaff) {
      final snap = await chat.get();
      if (!snap.exists) {
        batch.set(chat, {
          'studentName': sender.fullName,
          'lastMessageAt': FieldValue.serverTimestamp(),
          'lastMessageText': ChatRules.preview(clean),
          'unreadByStaff': 1,
          'unreadByStudent': 0,
          'status': 'open',
        });
      } else {
        batch.update(chat, {
          'lastMessageAt': FieldValue.serverTimestamp(),
          'lastMessageText': ChatRules.preview(clean),
          'unreadByStaff': FieldValue.increment(1),
          'status': 'open',
        });
      }
    } else {
      batch.update(chat, {
        'lastMessageAt': FieldValue.serverTimestamp(),
        'lastMessageText': ChatRules.preview(clean),
        'unreadByStudent': FieldValue.increment(1),
        'unreadByStaff': 0,
      });
    }
    batch.set(chat.collection('messages').doc(), {
      'text': clean,
      'senderUid': sender.uid,
      'senderName': sender.fullName,
      'senderRole': sender.isAdmin
          ? 'admin'
          : sender.isStaff
              ? 'staff'
              : 'student',
      if (reservationId != null) 'reservationId': reservationId,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  /// The reader has seen everything: clears their own counter.
  Future<void> markRead(String studentUid, {required bool asStaff}) =>
      _chat(studentUid).update(
          {asStaff ? 'unreadByStaff' : 'unreadByStudent': 0});

  /// F12-7: the staff mark the conversation as handled, or open it again.
  Future<void> setResolved(String studentUid, bool resolved) =>
      _chat(studentUid).update({'status': resolved ? 'resolved' : 'open'});
}
