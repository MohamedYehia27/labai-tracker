import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/chat_rules.dart';
import '../models/app_user.dart';
import '../models/chat.dart';

/// F12-8: while the app is running (open or in the background) it listens to
/// the chats that concern the signed-in person: a student to their own chat,
/// staff and admins to all of them. It keeps the number of unread messages
/// for the badge on the chat icon, and shows a local notification when a new
/// message arrives. What was already unread when the app started only counts
/// for the badge; and a chat that is open on screen gives no notification.
class ChatNotifier {
  ChatNotifier({required this.source, required this.show});

  /// The chats of this person, live.
  final Stream<List<Chat>> Function(AppUser user) source;

  /// Shows the notification for a chat with a new message.
  final Future<void> Function(Chat chat, {required bool forStaff}) show;

  /// Unread messages, for the badge.
  final ValueNotifier<int> unread = ValueNotifier(0);

  /// The student whose chat is on screen now (no notification for it).
  String? openChatUid;

  StreamSubscription<List<Chat>>? _sub;
  Map<String, int> _before = {};
  bool _first = true;

  void start(AppUser user) {
    stop();
    final forStaff = user.isStaff;
    _sub = source(user).listen((chats) {
      unread.value = forStaff
          ? ChatRules.unreadForStaff(chats)
          : chats.fold(0, (n, c) => n + c.unreadByStudent);
      if (!_first) {
        for (final c in ChatRules.withNewMessages(_before, chats,
            forStaff: forStaff)) {
          if (c.studentUid != openChatUid) {
            show(c, forStaff: forStaff).catchError((_) {});
          }
        }
      }
      _first = false;
      _before = {
        for (final c in chats)
          c.studentUid: forStaff ? c.unreadByStaff : c.unreadByStudent,
      };
    }, onError: (_) {});
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _before = {};
    _first = true;
    unread.value = 0;
    openChatUid = null;
  }
}
