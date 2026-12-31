import 'package:flutter/material.dart';

import '../../app/services.dart';
import '../../domain/chat_rules.dart';
import '../../domain/format.dart';
import '../../l10n/l10n.dart';
import '../../models/app_user.dart';
import '../../models/chat.dart';
import '../../theme/app_colors.dart';
import '../../widgets/messages.dart';
import '../../widgets/skeleton.dart';
import '../chat_screen.dart';

/// F12-4 (S-26): every chat, the newest message first, with the student's
/// name and the number of unread messages. Filter: open / resolved.
class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key, required this.user});

  final AppUser user;

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  late final Stream<List<Chat>> _stream = Services.chats.watchInbox();
  bool _resolved = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    return Scaffold(
      appBar: AppBar(title: Text(l.chatInboxTitle)),
      body: StreamBuilder<List<Chat>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
                icon: Icons.cloud_off_outlined,
                message: friendlyError(context, snapshot.error!));
          }
          if (!snapshot.hasData) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: SkeletonList(count: 4, itemHeight: 76),
            );
          }
          final all = snapshot.data!;
          final open = ChatRules.filterInbox(all, resolved: false);
          final done = ChatRules.filterInbox(all, resolved: true);
          final shown = _resolved ? done : open;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      key: const Key('filter-open'),
                      label: Text(l.chatFilterOpen(open.length)),
                      selected: !_resolved,
                      onSelected: (_) => setState(() => _resolved = false),
                    ),
                    ChoiceChip(
                      key: const Key('filter-resolved'),
                      label: Text(l.chatFilterResolved(done.length)),
                      selected: _resolved,
                      onSelected: (_) => setState(() => _resolved = true),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: shown.isEmpty
                    ? EmptyState(
                        icon: Icons.inbox_outlined, message: l.chatInboxEmpty)
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        children: [
                          for (final c in shown)
                            Card(
                              child: ListTile(
                                key: Key('inbox-${c.studentUid}'),
                                title: Text(c.studentName,
                                    style: TextStyle(
                                        fontWeight: c.unreadByStaff > 0
                                            ? FontWeight.w800
                                            : FontWeight.w600)),
                                subtitle: Text(c.lastMessageText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (c.lastMessageAt != null)
                                      Text(
                                          formatDateTime(c.lastMessageAt!, lang),
                                          style: const TextStyle(
                                              color: AppColors.muted,
                                              fontSize: 11)),
                                    if (c.unreadByStaff > 0)
                                      Badge(
                                          key: Key('unread-${c.studentUid}'),
                                          label: Text('${c.unreadByStaff}')),
                                  ],
                                ),
                                onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                        builder: (_) => ChatScreen(
                                            user: widget.user,
                                            studentUid: c.studentUid,
                                            studentName: c.studentName))),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
