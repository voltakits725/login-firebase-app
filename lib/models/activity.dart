import 'package:login_firebase/models/app_notification.dart';
import 'package:login_firebase/models/chat.dart';

enum ActivityKind { chat, notification }

class RecentActivity {
  final ActivityKind kind;
  final DateTime time;
  final String title;
  final String subtitle;
  final bool unread;
  final Conversation? chat;
  final AppNotification? notification;

  const RecentActivity({
    required this.kind,
    required this.time,
    required this.title,
    required this.subtitle,
    required this.unread,
    this.chat,
    this.notification,
  });

  static List<RecentActivity> merge({
    required List<Conversation> chats,
    required List<AppNotification> notifications,
    int limit = 3,
  }) {
    final all = <RecentActivity>[
      for (final c in chats)
        if (c.lastMessage != null)
          RecentActivity(
            kind: ActivityKind.chat,
            time: c.lastMessage!.createdAt,
            title: c.title,
            subtitle:
                '${c.lastMessage!.isMine ? 'Anda: ' : ''}${c.lastMessage!.body}',
            unread: c.unreadCount > 0,
            chat: c,
          ),
      for (final n in notifications)
        RecentActivity(
          kind: ActivityKind.notification,
          time: n.createdAt,
          title: n.title,
          subtitle: n.body,
          unread: !n.isRead,
          notification: n,
        ),
    ];
    all.sort((a, b) => b.time.compareTo(a.time));
    return all.take(limit).toList();
  }
}