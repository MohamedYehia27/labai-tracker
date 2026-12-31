import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/services.dart';
import '../data/chat_repository.dart';
import '../domain/chat_rules.dart';
import '../domain/format.dart';
import '../l10n/l10n.dart';
import '../models/app_user.dart';
import '../models/chat.dart';
import '../models/enums.dart';
import '../models/reservation.dart';
import '../theme/app_colors.dart';
import '../widgets/messages.dart';
import 'reservation_confirm_screen.dart';

/// F12 (S-25 for the student, S-27 for the staff): one conversation. The
/// student writes to the staff; any active staff member or admin answers and
/// their name is shown next to each answer. Messages are never edited or
/// deleted. The staff can mark the conversation handled; a new message from
/// the student opens it again.
class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.user,
    required this.studentUid,
    this.studentName = '',
    this.attachReservationId,
  });

  final AppUser user;

  /// The chat belongs to this student (the id of the chat document).
  final String studentUid;
  final String studentName;

  /// A booking to attach to the first message (opened from a booking page).
  final String? attachReservationId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  late final Stream<List<ChatMessage>> _messages =
      Services.chats.watchMessages(widget.studentUid);
  StreamSubscription<Chat?>? _chatSub;
  Chat? _chat;
  bool _chatLoaded = false;
  String? _attached;
  bool _sending = false;

  bool get _asStaff => widget.user.isStaff;

  @override
  void initState() {
    super.initState();
    _attached = widget.attachReservationId;
    Services.chatNotifier.openChatUid = widget.studentUid;
    _chatSub = Services.chats.watchChat(widget.studentUid).listen((c) {
      if (!mounted) return;
      setState(() {
        _chat = c;
        _chatLoaded = true;
      });
      final unread = c == null
          ? 0
          : (_asStaff ? c.unreadByStaff : c.unreadByStudent);
      if (unread > 0) {
        Services.chats
            .markRead(widget.studentUid, asStaff: _asStaff)
            .catchError((_) {});
      }
    }, onError: (_) {});
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    if (Services.chatNotifier.openChatUid == widget.studentUid) {
      Services.chatNotifier.openChatUid = null;
    }
    _chatSub?.cancel();
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = context.l10n;
    setState(() => _sending = true);
    try {
      await Services.chats.send(
        sender: widget.user,
        studentUid: widget.studentUid,
        text: _text.text,
        reservationId: _attached,
      );
      if (!mounted) return;
      _text.clear();
      setState(() => _attached = null);
    } on ChatTextException catch (e) {
      if (mounted) {
        showMessage(
            context,
            e.problem == ChatTextProblem.empty
                ? l.chatEmptyError
                : l.chatTooLong(ChatRules.maxLength),
            error: true);
      }
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _pickBooking() async {
    final l = context.l10n;
    final lang = context.lang;
    final picked = await showModalBottomSheet<Reservation>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: StreamBuilder<List<Reservation>>(
          stream: Services.reservations.watchMine(widget.user.uid),
          builder: (context, snapshot) {
            final list = snapshot.data ?? const <Reservation>[];
            return ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text(l.chatPickBooking,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                ),
                if (snapshot.hasData && list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(l.chatNoBookings),
                  ),
                for (final r in list)
                  ListTile(
                    key: Key('pick-${r.id}'),
                    title: Text(r.titleFor(lang)),
                    subtitle: Text(l.bookingRange(formatDay(r.startDate, lang),
                        formatDay(r.endDate, lang), r.days)),
                    onTap: () => Navigator.of(context).pop(r),
                  ),
              ],
            );
          },
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _attached = picked.id);
  }

  Future<void> _toggleResolved() async {
    final chat = _chat;
    if (chat == null) return;
    try {
      await Services.chats.setResolved(widget.studentUid, !chat.isResolved);
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(context, e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = _chat?.studentName.isNotEmpty == true
        ? _chat!.studentName
        : widget.studentName;
    return Scaffold(
      appBar: AppBar(
        title: Text(_asStaff && name.isNotEmpty ? name : l.chatWithStaff),
        actions: [
          if (_asStaff && _chat != null)
            TextButton.icon(
              key: const Key('resolve-chat'),
              onPressed: _toggleResolved,
              icon: Icon(_chat!.isResolved
                  ? Icons.replay_rounded
                  : Icons.check_circle_outline_rounded),
              label: Text(_chat!.isResolved ? l.chatReopen : l.chatMarkResolved),
            ),
        ],
      ),
      body: Column(
        children: [
          if (_asStaff) _StudentPanel(studentUid: widget.studentUid, name: name),
          if (_asStaff && _chat?.isResolved == true)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(l.chatResolvedNote,
                  style: const TextStyle(
                      color: AppColors.muted, fontWeight: FontWeight.w600)),
            ),
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: _messages,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return EmptyState(
                      icon: Icons.error_outline_rounded,
                      message: friendlyError(context, snapshot.error!));
                }
                final list = snapshot.data;
                if (list == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (list.isEmpty && _chatLoaded) {
                  return EmptyState(
                      icon: Icons.chat_bubble_outline_rounded,
                      message: l.chatEmpty);
                }
                return ListView.builder(
                  controller: _scroll,
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final m = list[list.length - 1 - i];
                    final mine = _asStaff ? !m.fromStudent : m.fromStudent;
                    return _Bubble(message: m, mine: mine, user: widget.user);
                  },
                );
              },
            ),
          ),
          _composer(context),
        ],
      ),
    );
  }

  Widget _composer(BuildContext context) {
    final l = context.l10n;
    final length = _text.text.trim().length;
    final problem = ChatRules.validate(_text.text);
    return Material(
      elevation: 6,
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_attached != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: InputChip(
                    key: const Key('attached-booking'),
                    avatar: const Icon(Icons.event_note_outlined, size: 18),
                    label: Text(l.chatAttachedBooking),
                    onDeleted: () => setState(() => _attached = null),
                    deleteButtonTooltipMessage: l.chatRemoveAttachment,
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (!_asStaff)
                    IconButton(
                      key: const Key('attach-booking'),
                      tooltip: l.chatAttachBooking,
                      onPressed: _sending ? null : _pickBooking,
                      icon: const Icon(Icons.attach_file_rounded),
                    ),
                  Expanded(
                    child: TextField(
                      key: const Key('chat-input'),
                      controller: _text,
                      minLines: 1,
                      maxLines: 5,
                      textInputAction: TextInputAction.newline,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(ChatRules.maxLength),
                      ],
                      decoration: InputDecoration(
                        hintText: l.chatHint,
                        counterText: '',
                        isDense: true,
                      ),
                    ),
                  ),
                  IconButton.filled(
                    key: const Key('chat-send'),
                    tooltip: l.chatSend,
                    onPressed: _sending || problem != null ? null : _send,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 56, top: 2),
                  child: Text(l.chatCounter(length, ChatRules.maxLength),
                      key: const Key('chat-counter'),
                      style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// S-27: who the student is and what they have open.
class _StudentPanel extends StatelessWidget {
  const _StudentPanel({required this.studentUid, required this.name});

  final String studentUid;
  final String name;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final now = DateTime.now();
    return Container(
      width: double.infinity,
      color: AppColors.tint,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: StreamBuilder<List<Reservation>>(
        stream: Services.reservations.watchMine(studentUid),
        builder: (context, snapshot) {
          final open = (snapshot.data ?? const <Reservation>[])
              .where((r) => r.status.isOpen && !r.isExpiredAt(now))
              .length;
          return Text('${l.chatStudentInfo(name)} · ${l.chatOpenBookings(open)}',
              key: const Key('student-panel'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13));
        },
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.mine, required this.user});

  final ChatMessage message;
  final bool mine;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final at = message.createdAt;
    final bg = mine ? AppColors.teal : AppColors.surface;
    final fg = mine ? Colors.white : AppColors.ink;
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        key: Key('msg-${message.id}'),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: mine ? null : Border.all(color: AppColors.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The name of whoever answered, next to each answer (F12-5).
            if (!message.fromStudent)
              Text(
                  message.senderRole == 'admin'
                      ? '${message.senderName} · ${l.roleAdmin}'
                      : '${message.senderName} · ${l.roleStaff}',
                  style: TextStyle(
                      color: fg.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w800,
                      fontSize: 12)),
            if (message.reservationId != null)
              _BookingChip(
                  reservationId: message.reservationId!,
                  user: user,
                  onDark: mine),
            Text(message.text, style: TextStyle(color: fg, height: 1.3)),
            if (at != null)
              Text(formatDateTime(at, lang),
                  style: TextStyle(
                      color: fg.withValues(alpha: 0.7), fontSize: 10)),
          ],
        ),
      ),
    );
  }
}

/// F12-6: the booking a message is about; tap shows its details.
class _BookingChip extends StatelessWidget {
  const _BookingChip(
      {required this.reservationId, required this.user, required this.onDark});

  final String reservationId;
  final AppUser user;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    return FutureBuilder<Reservation?>(
      future: Services.reservations.get(reservationId),
      builder: (context, snapshot) {
        final r = snapshot.data;
        final label = r == null
            ? l.chatBookingLoading
            : l.chatBookingChip(
                r.titleFor(lang),
                l.bookingRange(formatDay(r.startDate, lang),
                    formatDay(r.endDate, lang), r.days));
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: ActionChip(
            key: Key('booking-chip-$reservationId'),
            avatar: const Icon(Icons.event_note_outlined, size: 16),
            label: Text(label, style: const TextStyle(fontSize: 12)),
            onPressed: r == null
                ? null
                : () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ReservationConfirmScreen(
                          user: user, reservationId: reservationId),
                    )),
          ),
        );
      },
    );
  }
}
