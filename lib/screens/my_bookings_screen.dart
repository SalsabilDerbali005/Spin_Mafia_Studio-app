
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../widgets/shared_widgets.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});
  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> with SingleTickerProviderStateMixin {
  final _data = AppData();
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _tab.addListener(() => setState(() {}));
  }

  @override
  void dispose() { _tab.dispose(); super.dispose(); }

  List<Booking> get _active    => _data.myAllBookings.where((b) => b.isActive).toList();
  List<Booking> get _history   => _data.myAllBookings.where((b) => !b.isActive).toList();

  void _doCancel(Booking b) {
    if (!b.canCancel) {
      showSnack(context, '⛔ Délai de 5 minutes dépassé.', error: true);
      return;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Annuler ?', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text('Bike ${b.bikeNumber} — ${b.dayLabel} à ${b.time}',
            style: const TextStyle(color: AppColors.textSub, fontSize: 14)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Non', style: TextStyle(color: AppColors.textSub))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final ok = _data.cancelBooking(b.id);
              showSnack(context, ok ? '✅ Annulée avec succès.' : '⛔ Impossible.', error: !ok);
              if (ok) setState(() {});
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: const Text('Oui, annuler'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Mes réservations'),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        bottom: TabBar(
          controller: _tab,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSub,
          indicatorColor: AppColors.primary,
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: [
            Tab(text: 'Actives (${_active.length})'),
            Tab(text: 'Historique (${_history.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          // ── Active ─────────────────────────
          _active.isEmpty
            ? const EmptyState(emoji: '🎫', message: 'Aucune réservation active',
                subMessage: 'Réservez un bike depuis le planning.')
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _active.length,
                itemBuilder: (_, i) => _BookingCard(
                  booking: _active[i],
                  onCancel: () => _doCancel(_active[i]),
                ),
              ),

          // ── History ─────────────────────────
          _history.isEmpty
            ? const EmptyState(emoji: '📋', message: 'Aucun historique', subMessage: 'Vos séances passées apparaîtront ici.')
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _history.length,
                itemBuilder: (_, i) => _BookingCard(booking: _history[i]),
              ),
        ],
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback? onCancel;
  const _BookingCard({required this.booking, this.onCancel});

  Color get _levelColor {
    switch (booking.level) {
      case CourseLevel.debutant:      return AppColors.success;
      case CourseLevel.intermediaire: return const Color(0xFF06B6D4);
      case CourseLevel.avance:        return AppColors.primary;
    }
  }

  String get _statusLabel {
    switch (booking.status) {
      case BookingStatus.confirmed:  return '✅ Confirmé';
      case BookingStatus.cancelled:  return '❌ Annulé';
      case BookingStatus.completed:  return '🏁 Complété';
    }
  }

  Color get _statusColor {
    switch (booking.status) {
      case BookingStatus.confirmed:  return AppColors.success;
      case BookingStatus.cancelled:  return AppColors.error;
      case BookingStatus.completed:  return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: booking.canCancel ? AppColors.warning.withOpacity(0.5) : AppColors.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(children: [
        // Top strip by level color
        Container(height: 4, decoration: BoxDecoration(
            color: _levelColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(16)))),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(booking.courseTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.textMain)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Text(_statusLabel,
                    style: TextStyle(color: _statusColor, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ]),
            const SizedBox(height: 10),
            // Info grid
            Row(children: [
              Expanded(child: _InfoCell(Icons.calendar_today_outlined, 'Jour', booking.dayLabel)),
              Expanded(child: _InfoCell(Icons.access_time, 'Heure', booking.time)),
              Expanded(child: _InfoCell(Icons.directions_bike_outlined, 'Bike', '#${booking.bikeNumber}')),
              Expanded(child: _InfoCell(Icons.meeting_room_outlined, 'Salle', booking.room.replaceFirst('Salle ', 'S.'))),
            ]),
            if (booking.canCancel) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.warning.withOpacity(0.3))),
                child: Row(children: [
                  const Icon(Icons.timer_outlined, size: 14, color: AppColors.warning),
                  const SizedBox(width: 6),
                  Text('Annulable encore ${booking.cancelMinutesLeft} min',
                      style: const TextStyle(fontSize: 12, color: AppColors.warning, fontWeight: FontWeight.w600)),
                  const Spacer(),
                  GestureDetector(
                    onTap: onCancel,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                          color: AppColors.error, borderRadius: BorderRadius.circular(8)),
                      child: const Text('Annuler', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ]),
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}

class _InfoCell extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoCell(this.icon, this.label, this.value);
  @override
  Widget build(BuildContext context) => Column(children: [
    Icon(icon, size: 14, color: AppColors.primary),
    const SizedBox(height: 2),
    Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.textMain)),
    Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textSub)),
  ]);
}
