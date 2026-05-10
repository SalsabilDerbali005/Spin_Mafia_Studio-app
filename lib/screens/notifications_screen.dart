
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../widgets/shared_widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _data = AppData();

  @override
  void initState() {
    super.initState();
    // Mark all read after 1 s
    Future.delayed(const Duration(seconds: 1), () {
      _data.markAllNotificationsRead();
      if (mounted) setState(() {});
    });
  }

  String _ago(DateTime dt) {
    final d = DateTime.now().difference(dt);
    if (d.inSeconds < 60) return 'À l\'instant';
    if (d.inMinutes < 60) return 'Il y a ${d.inMinutes} min';
    if (d.inHours < 24)   return 'Il y a ${d.inHours}h';
    return 'Il y a ${d.inDays}j';
  }

  IconData _icon(NotifType t) {
    switch (t) {
      case NotifType.booking:      return Icons.check_circle_outline;
      case NotifType.cancellation: return Icons.cancel_outlined;
      case NotifType.reminder:     return Icons.alarm;
      case NotifType.planExpiry:   return Icons.card_membership_outlined;
      case NotifType.welcome:      return Icons.waving_hand_outlined;
      case NotifType.playlist:     return Icons.music_note_outlined;
    }
  }

  Color _color(NotifType t) {
    switch (t) {
      case NotifType.booking:      return AppColors.success;
      case NotifType.cancellation: return AppColors.error;
      case NotifType.reminder:     return AppColors.warning;
      case NotifType.planExpiry:   return AppColors.secondary;
      case NotifType.welcome:      return AppColors.primary;
      case NotifType.playlist:     return const Color(0xFF8B5CF6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifs = _data.notifications;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Notifications'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        actions: [
          if (notifs.any((n) => !n.isRead))
            TextButton(
              onPressed: () { _data.markAllNotificationsRead(); setState(() {}); },
              child: const Text('Tout lire', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
      body: notifs.isEmpty
          ? const EmptyState(emoji: '🔔', message: 'Aucune notification',
              subMessage: 'Vos activités apparaîtront ici.')
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: notifs.length,
              itemBuilder: (_, i) {
                final n = notifs[i];
                final c = _color(n.type);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: n.isRead ? AppColors.border : c.withOpacity(0.35),
                      width: n.isRead ? 1 : 1.5,
                    ),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      width: 42, height: 42,
                      decoration: BoxDecoration(
                          color: c.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                      child: Icon(_icon(n.type), color: c, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(n.title,
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13,
                                color: n.isRead ? AppColors.textSub : AppColors.textMain))),
                        if (!n.isRead)
                          Container(width: 8, height: 8,
                              decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
                      ]),
                      const SizedBox(height: 3),
                      Text(n.body, style: const TextStyle(fontSize: 12, color: AppColors.textSub, height: 1.4)),
                      const SizedBox(height: 5),
                      Text(_ago(n.createdAt), style: const TextStyle(fontSize: 10, color: AppColors.textSub)),
                    ])),
                  ]),
                );
              },
            ),
    );
  }
}
