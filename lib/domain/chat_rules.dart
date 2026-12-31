import '../models/chat.dart';

enum ChatTextProblem { empty, tooLong }

/// F12 rules. Pure Dart, no Firebase.
class ChatRules {
  ChatRules._();

  /// F12-2: a message has 1 to 1000 characters.
  static const int maxLength = 1000;

  /// The chat summary shows the first characters of the last message.
  static const int previewLength = 100;

  /// The text to send is trimmed first; blank or too long is refused.
  static ChatTextProblem? validate(String text) {
    final t = text.trim();
    if (t.isEmpty) return ChatTextProblem.empty;
    if (t.length > maxLength) return ChatTextProblem.tooLong;
    return null;
  }

  static String preview(String text) {
    final t = text.trim();
    return t.length <= previewLength ? t : t.substring(0, previewLength);
  }

  /// F12-4: newest message first.
  static List<Chat> sortInbox(Iterable<Chat> chats) => chats.toList()
    ..sort((a, b) => (b.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0))
        .compareTo(a.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0)));

  /// F12-7: the open or the resolved conversations, in inbox order.
  static List<Chat> filterInbox(Iterable<Chat> chats,
          {required bool resolved}) =>
      sortInbox(chats.where((c) => c.isResolved == resolved));

  /// Unread messages over all chats, for the badge of the staff.
  static int unreadForStaff(Iterable<Chat> chats) =>
      chats.fold(0, (n, c) => n + c.unreadByStaff);

  /// The chats that got more unread messages than before: those get a
  /// notification (F12-8). [before] maps a student uid to its old count.
  static List<Chat> withNewMessages(
          Map<String, int> before, Iterable<Chat> now,
          {required bool forStaff}) =>
      [
        for (final c in now)
          if ((forStaff ? c.unreadByStaff : c.unreadByStudent) >
              (before[c.studentUid] ?? 0))
            c,
      ];
}
