import 'package:flutter/material.dart';

import '../app/services.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../screens/chat_screen.dart';
import '../screens/staff/inbox_screen.dart';
import '../theme/app_colors.dart';

/// F12-8: the chat icon of a student with the number of unread replies.
/// Opens the student's chat. Draws nothing for staff and admins.
class ChatButton extends StatelessWidget {
  const ChatButton({super.key, required this.user, this.onDark = true});

  final AppUser user;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    if (user.isStaff) return const SizedBox.shrink();
    return ValueListenableBuilder<int>(
      valueListenable: Services.chatNotifier.unread,
      builder: (context, count, _) => Material(
        color: onDark ? AppColors.tealDark : AppColors.tint,
        shape: const CircleBorder(),
        child: InkWell(
          key: const Key('chat-button'),
          customBorder: const CircleBorder(),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ChatScreen(user: user, studentUid: user.uid))),
          child: Tooltip(
            message: context.l10n.chatTooltip(count),
            child: SizedBox.square(
              dimension: 48,
              child: Center(
                child: Badge(
                  isLabelVisible: count > 0,
                  label: Text('$count', key: const Key('chat-count')),
                  child: Icon(Icons.chat_bubble_outline_rounded,
                      color: onDark ? Colors.white : AppColors.ink),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// F12-4: for staff and admins, the way into the message inbox, with the
/// number of unread messages.
class InboxEntry extends StatelessWidget {
  const InboxEntry({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ValueListenableBuilder<int>(
      valueListenable: Services.chatNotifier.unread,
      builder: (context, count, _) => Card(
        child: ListTile(
          key: const Key('inbox-entry'),
          leading: Badge(
            isLabelVisible: count > 0,
            label: Text('$count', key: const Key('inbox-count')),
            child: const Icon(Icons.forum_outlined, color: AppColors.onTint),
          ),
          title: Text(l.chatInboxTitle,
              style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: count > 0 ? Text(l.chatInboxUnread(count)) : null,
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => InboxScreen(user: user))),
        ),
      ),
    );
  }
}
