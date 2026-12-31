// ignore_for_file: prefer_const_constructors
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:labai_tracker/app/chat_notifier.dart';
import 'package:labai_tracker/app/services.dart';
import 'package:labai_tracker/data/chat_repository.dart';
import 'package:labai_tracker/data/reservation_repository.dart';
import 'package:labai_tracker/domain/chat_rules.dart';
import 'package:labai_tracker/l10n/l10n.dart';
import 'package:labai_tracker/models/app_user.dart';
import 'package:labai_tracker/models/chat.dart';
import 'package:labai_tracker/models/reservation.dart';
import 'package:labai_tracker/screens/chat_screen.dart';
import 'package:labai_tracker/screens/staff/inbox_screen.dart';
import 'package:labai_tracker/widgets/chat_button.dart';

Chat _chat(String uid, String name, int minute,
        {int staff = 0, int student = 0, bool resolved = false, String text = 't'}) =>
    Chat(
      studentUid: uid,
      studentName: name,
      lastMessageAt: DateTime(2026, 12, 1, 10, minute),
      lastMessageText: text,
      unreadByStaff: staff,
      unreadByStudent: student,
      status: resolved ? ChatStatus.resolved : ChatStatus.open,
    );

/// In-memory chats: what Firestore would hold, and the same rules for the
/// counters as firestore.rules.
class _FakeChats extends Fake implements ChatRepository {
  final Map<String, Chat> chats = {};
  final Map<String, List<ChatMessage>> messages = {};
  final _changes = StreamController<void>.broadcast();
  var _n = 0;

  void _ping() => _changes.add(null);

  @override
  Stream<Chat?> watchChat(String uid) async* {
    yield chats[uid];
    await for (final _ in _changes.stream) {
      yield chats[uid];
    }
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String uid) async* {
    yield List.of(messages[uid] ?? const []);
    await for (final _ in _changes.stream) {
      yield List.of(messages[uid] ?? const []);
    }
  }

  @override
  Stream<List<Chat>> watchInbox() async* {
    yield ChatRules.sortInbox(chats.values);
    await for (final _ in _changes.stream) {
      yield ChatRules.sortInbox(chats.values);
    }
  }

  @override
  Future<void> send({
    required AppUser sender,
    required String studentUid,
    required String text,
    String? reservationId,
  }) async {
    final problem = ChatRules.validate(text);
    if (problem != null) throw ChatTextException(problem);
    final old = chats[studentUid];
    final fromStudent = !sender.isStaff;
    chats[studentUid] = Chat(
      studentUid: studentUid,
      studentName: old?.studentName ?? sender.fullName,
      lastMessageAt: DateTime.now(),
      lastMessageText: ChatRules.preview(text),
      unreadByStaff: fromStudent ? (old?.unreadByStaff ?? 0) + 1 : 0,
      unreadByStudent: fromStudent ? (old?.unreadByStudent ?? 0) : (old?.unreadByStudent ?? 0) + 1,
      status: fromStudent ? ChatStatus.open : (old?.status ?? ChatStatus.open),
    );
    (messages[studentUid] ??= []).add(ChatMessage(
      id: 'm${_n++}',
      text: text.trim(),
      senderUid: sender.uid,
      senderName: sender.fullName,
      senderRole: sender.isAdmin ? 'admin' : sender.isStaff ? 'staff' : 'student',
      reservationId: reservationId,
      createdAt: DateTime.now(),
    ));
    _ping();
  }

  @override
  Future<void> markRead(String studentUid, {required bool asStaff}) async {
    final c = chats[studentUid];
    if (c == null) return;
    chats[studentUid] = Chat(
      studentUid: c.studentUid,
      studentName: c.studentName,
      lastMessageAt: c.lastMessageAt,
      lastMessageText: c.lastMessageText,
      unreadByStaff: asStaff ? 0 : c.unreadByStaff,
      unreadByStudent: asStaff ? c.unreadByStudent : 0,
      status: c.status,
    );
    _ping();
  }

  @override
  Future<void> setResolved(String studentUid, bool resolved) async {
    final c = chats[studentUid]!;
    chats[studentUid] = Chat(
      studentUid: c.studentUid,
      studentName: c.studentName,
      lastMessageAt: c.lastMessageAt,
      lastMessageText: c.lastMessageText,
      unreadByStaff: c.unreadByStaff,
      unreadByStudent: c.unreadByStudent,
      status: resolved ? ChatStatus.resolved : ChatStatus.open,
    );
    _ping();
  }
}

class _NoBookings extends Fake implements ReservationRepository {
  @override
  Stream<List<Reservation>> watchMine(String uid) => Stream.value(const []);

  @override
  Future<Reservation?> get(String id) async => null;
}

void main() {
  group('ChatRules', () {
    test('a message has 1 to 1000 characters after trimming', () {
      expect(ChatRules.validate(''), ChatTextProblem.empty);
      expect(ChatRules.validate('   \n '), ChatTextProblem.empty);
      expect(ChatRules.validate('a'), isNull);
      expect(ChatRules.validate('  hi  '), isNull);
      expect(ChatRules.validate('x' * 1000), isNull);
      expect(ChatRules.validate('x' * 1001), ChatTextProblem.tooLong);
    });

    test('the summary shows the first 100 characters', () {
      expect(ChatRules.preview(' short '), 'short');
      expect(ChatRules.preview('y' * 300).length, 100);
    });

    test('the inbox is sorted by the last message, newest first', () {
      final sorted = ChatRules.sortInbox([
        _chat('a', 'A', 5),
        _chat('b', 'B', 30),
        _chat('c', 'C', 15),
      ]);
      expect(sorted.map((c) => c.studentUid), ['b', 'c', 'a']);
    });

    test('open and resolved are separated, each newest first', () {
      final all = [
        _chat('a', 'A', 5),
        _chat('b', 'B', 30, resolved: true),
        _chat('c', 'C', 15),
        _chat('d', 'D', 20, resolved: true),
      ];
      expect(ChatRules.filterInbox(all, resolved: false).map((c) => c.studentUid),
          ['c', 'a']);
      expect(ChatRules.filterInbox(all, resolved: true).map((c) => c.studentUid),
          ['b', 'd']);
    });

    test('unread messages are counted for the staff', () {
      expect(
          ChatRules.unreadForStaff(
              [_chat('a', 'A', 1, staff: 2), _chat('b', 'B', 2, staff: 3), _chat('c', 'C', 3)]),
          5);
    });

    test('only chats with MORE unread than before are new', () {
      final now = [_chat('a', 'A', 1, staff: 2), _chat('b', 'B', 2, staff: 1), _chat('c', 'C', 3, staff: 1)];
      final fresh = ChatRules.withNewMessages({'a': 2, 'b': 0}, now, forStaff: true);
      expect(fresh.map((c) => c.studentUid), ['b', 'c']);
      final student = ChatRules.withNewMessages(
          {'a': 1}, [_chat('a', 'A', 1, student: 2)], forStaff: false);
      expect(student.length, 1);
    });
  });

  group('ChatNotifier', () {
    test('badge from the start, notification only for later messages', () async {
      final feed = StreamController<List<Chat>>();
      final shown = <String>[];
      final n = ChatNotifier(
          source: (_) => feed.stream,
          show: (c, {required forStaff}) async => shown.add(c.studentUid));
      n.start(AppUser(uid: 's', fullName: 'S', studentNo: '', role: 'staff'));
      feed.add([_chat('a', 'A', 1, staff: 2)]);
      await Future<void>.delayed(Duration.zero);
      expect(n.unread.value, 2);
      expect(shown, isEmpty); // already unread when the app started

      feed.add([_chat('a', 'A', 2, staff: 3), _chat('b', 'B', 3, staff: 1)]);
      await Future<void>.delayed(Duration.zero);
      expect(n.unread.value, 4);
      expect(shown, ['a', 'b']);

      n.openChatUid = 'a'; // the chat is on screen: no notification
      feed.add([_chat('a', 'A', 4, staff: 4), _chat('b', 'B', 3, staff: 1)]);
      await Future<void>.delayed(Duration.zero);
      expect(shown, ['a', 'b']);

      feed.add([_chat('a', 'A', 4, staff: 0), _chat('b', 'B', 3, staff: 1)]);
      await Future<void>.delayed(Duration.zero);
      expect(n.unread.value, 1);
      n.stop();
      expect(n.unread.value, 0);
      await feed.close();
    });
  });

  group('screens', () {
    const alice = AppUser(uid: 'alice', fullName: 'Alice Cohen', studentNo: '1');
    const sam = AppUser(uid: 'sam', fullName: 'Sam Staff', studentNo: '', role: 'staff');
    late _FakeChats repo;

    Future<void> pump(WidgetTester tester, Widget home) async {
      tester.view.physicalSize = const Size(900, 2400);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLanguage.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: home,
      ));
      await tester.pump();
      await tester.pump();
    }

    setUp(() async {
      await initializeDateFormatting();
      repo = _FakeChats();
      Services.chats = repo;
      Services.reservations = _NoBookings();
      Services.chatNotifier.stop();
    });

    testWidgets('the student writes; the counter counts; staff see and answer',
        (tester) async {
      await pump(tester, ChatScreen(user: alice, studentUid: 'alice'));
      expect(find.text('No messages yet.'), findsOneWidget);
      expect(find.text('0/1000'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('chat-input')), 'Hello staff');
      await tester.pump();
      expect(find.text('11/1000'), findsOneWidget);
      await tester.tap(find.byKey(const Key('chat-send')));
      await tester.pump();
      await tester.pump();
      expect(find.text('Hello staff'), findsOneWidget);
      expect(repo.chats['alice']!.unreadByStaff, 1);

      // the staff open the same chat and answer
      await pump(tester,
          ChatScreen(
              key: const ValueKey('staff'),
              user: sam,
              studentUid: 'alice',
              studentName: 'Alice Cohen'));
      expect(find.text('Hello staff'), findsOneWidget);
      expect(find.byKey(const Key('student-panel')), findsOneWidget);
      await tester.pump();
      await tester.pump();
      expect(repo.chats['alice']!.unreadByStaff, 0); // read on open
      await tester.enterText(find.byKey(const Key('chat-input')), 'Come at 10');
      await tester.pump();
      await tester.tap(find.byKey(const Key('chat-send')));
      await tester.pump();
      await tester.pump();
      expect(find.text('Come at 10'), findsOneWidget);
      expect(find.textContaining('Sam Staff'), findsWidgets); // the name by the reply
      expect(repo.chats['alice']!.unreadByStudent, 1);
    });

    testWidgets('an empty message cannot be sent', (tester) async {
      await pump(tester, ChatScreen(user: alice, studentUid: 'alice'));
      final send = tester.widget<IconButton>(find.byKey(const Key('chat-send')));
      expect(send.onPressed, isNull);
      await tester.enterText(find.byKey(const Key('chat-input')), '   ');
      await tester.pump();
      expect(tester.widget<IconButton>(find.byKey(const Key('chat-send'))).onPressed, isNull);
    });

    testWidgets('the mark-resolved button works, and the student reopens it',
        (tester) async {
      await repo.send(sender: alice, studentUid: 'alice', text: 'help');
      await pump(tester, ChatScreen(user: sam, studentUid: 'alice'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('resolve-chat')));
      await tester.pump();
      await tester.pump();
      expect(repo.chats['alice']!.isResolved, isTrue);
      expect(find.text('Reopen'), findsOneWidget);
      await repo.send(sender: alice, studentUid: 'alice', text: 'one more thing');
      expect(repo.chats['alice']!.isResolved, isFalse);
    });

    testWidgets('the inbox lists chats by last message, with unread and a filter',
        (tester) async {
      repo.chats['a'] = _chat('a', 'Ann', 5, staff: 2, text: 'older');
      repo.chats['b'] = _chat('b', 'Ben', 30, staff: 0, text: 'newest');
      repo.chats['c'] = _chat('c', 'Cat', 15, resolved: true, text: 'done');
      await pump(tester, InboxScreen(user: sam));
      expect(find.text('Open (2)'), findsOneWidget);
      expect(find.text('Resolved (1)'), findsOneWidget);
      final ben = tester.getTopLeft(find.byKey(const Key('inbox-b'))).dy;
      final ann = tester.getTopLeft(find.byKey(const Key('inbox-a'))).dy;
      expect(ben, lessThan(ann)); // newest first
      expect(find.byKey(const Key('unread-a')), findsOneWidget);
      expect(find.byKey(const Key('unread-b')), findsNothing);
      expect(find.byKey(const Key('inbox-c')), findsNothing);
      await tester.tap(find.byKey(const Key('filter-resolved')));
      await tester.pump();
      expect(find.byKey(const Key('inbox-c')), findsOneWidget);
      expect(find.byKey(const Key('inbox-a')), findsNothing);
    });

    testWidgets('the chat icon belongs to students; staff get the inbox entry',
        (tester) async {
      await pump(tester, Scaffold(body: Column(children: [
        ChatButton(user: sam),
        InboxEntry(user: sam),
      ])));
      expect(find.byKey(const Key('chat-button')), findsNothing);
      expect(find.byKey(const Key('inbox-entry')), findsOneWidget);

      await pump(tester, Scaffold(body: ChatButton(user: alice)));
      expect(find.byKey(const Key('chat-button')), findsOneWidget);
    });
  });
}
