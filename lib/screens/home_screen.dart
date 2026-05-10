// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../widgets/shared_widgets.dart';
import 'booking_screen.dart';
import 'coach_detail_screen.dart';
import 'notifications_screen.dart';
import 'my_bookings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _data = AppData();

  @override
  Widget build(BuildContext context) {
    final user        = _data.currentUser;
    final active      = _data.myActiveBookings;
    final todayIndex  = DateTime.now().weekday - 1; // 0=Mon
    final todayCourses= _data.coursesForDay(todayIndex).take(4).toList();
    final plan        = user?.planId != null ? _data.planById(user!.planId!) : null;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => setState(() {}),
        child: CustomScrollView(
          slivers: [
            // ── AppBar ──────────────────────────────
            SliverAppBar(
              floating: true, snap: true,
              backgroundColor: AppColors.bg,
              elevation: 0,
              title: Row(children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGrad,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Center(
                    child: Text('SM', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 10),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Let\'s go Mafia😎', style: TextStyle(fontSize: 11, color: AppColors.textSub, fontWeight: FontWeight.w400)),
                  Text(user?.name.split(' ').first ?? 'Rider',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textMain)),
                ]),
              ]),
              actions: [
                GestureDetector(
                  onTap: () => Navigator.push(context, _route(const NotificationsScreen())).then((_) => setState(() {})),
                  child: Stack(children: [
                    Container(
                      margin: const EdgeInsets.only(right: 8),
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white, borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(Icons.notifications_outlined, color: AppColors.textMain, size: 20),
                    ),
                    if (_data.unreadNotifCount > 0)
                      Positioned(top: 4, right: 12,
                        child: Container(
                          width: 16, height: 16,
                          decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                          child: Center(child: Text('${_data.unreadNotifCount}',
                              style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800))),
                        ),
                      ),
                  ]),
                ),
              ],
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  // ── Hero / Plan card ───────────────────
                  _PlanHeroCard(plan: plan, user: user),
                  const SizedBox(height: 20),

                  // ── Stats ──────────────────────────────
                  Row(children: [
                    StatCard(value: '${active.length}', label: 'Réservations\nactives', emoji: '🎫'),
                    const SizedBox(width: 10),
                    StatCard(value: '${_data.myAllBookings.length}', label: 'Séances\ntotales', emoji: '🚴'),
                    const SizedBox(width: 10),
                    StatCard(value: _data.coaches.length.toString(), label: 'Nos\ncoachs', emoji: '👥'),
                  ]),
                  const SizedBox(height: 20),

                  // ── Coaches ────────────────────────────
                  SectionHeader(title: 'Nos coachs', actionLabel: 'Voir tous', onAction: null),
                  const SizedBox(height: 12),
                  SizedBox(height: 106,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _data.coaches.length,
                      itemBuilder: (ctx, i) => _CoachItem(
                        coach: _data.coaches[i],
                        onTap: () => Navigator.push(context, _route(CoachDetailScreen(coach: _data.coaches[i]))),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Active bookings ────────────────────
                  SectionHeader(
                    title: 'Mes réservations',
                    actionLabel: 'Toutes',
                    onAction: () => Navigator.push(context, _route(const MyBookingsScreen())).then((_) => setState(() {})),
                  ),
                  const SizedBox(height: 12),
                  if (active.isEmpty)
                    _EmptyBox(icon: Icons.calendar_today_outlined,
                        text: 'Aucune réservation active.\nConsultez le planning pour réserver un bike !')
                  else
                    ...active.take(3).map((b) => _BookingTile(booking: b,
                        onCancel: () => _cancel(b),
                        onRefresh: () => setState(() {}))),
                  const SizedBox(height: 20),

                  // ── Today's courses ────────────────────
                  SectionHeader(title: "Cours d'aujourd'hui"),
                  const SizedBox(height: 12),
                  if (todayCourses.isEmpty)
                    _EmptyBox(icon: Icons.event_busy_outlined, text: 'Aucun cours aujourd\'hui.')
                  else
                    ...todayCourses.map((c) => _MiniCourseCard(course: c, onTap: () async {
                      await Navigator.push(context, _route(BookingScreen(course: c)));
                      setState(() {});
                    })),

                  const SizedBox(height: 24),

                  // ── Studio info banner ─────────────────
                  _StudioBanner(),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _cancel(Booking b) {
    if (!b.canCancel) {
      showSnack(context, '⛔ Annulation impossible après 5 minutes.', error: true);
      return;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Annuler la réservation ?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        content: Text('Bike ${b.bikeNumber} — ${b.dayLabel} à ${b.time}\n\nCette action est irréversible.',
            style: const TextStyle(fontSize: 14, color: AppColors.textSub)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: const Text('Non', style: TextStyle(color: AppColors.textSub))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final ok = _data.cancelBooking(b.id);
              if (ok) {
                showSnack(context, '✅ Réservation annulée.');
                setState(() {});
              } else {
                showSnack(context, '⛔ Impossible d\'annuler.', error: true);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: const Text('Oui, annuler'),
          ),
        ],
      ),
    );
  }
}

// ══ LOCAL WIDGETS ══════════════════════════════

class _PlanHeroCard extends StatelessWidget {
  final Plan? plan;
  final AppUser? user;
  const _PlanHeroCard({this.plan, this.user});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGrad,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            plan != null ? 'Abonnement ${plan!.name}' : 'Aucun abonnement actif',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(user?.level ?? 'Bienvenue !',
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
          if (user?.planExpiry != null) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
              child: Text(
                'Expire le ${user!.planExpiry!.day}/${user!.planExpiry!.month}/${user!.planExpiry!.year}',
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500),
              ),
            ),
          ] else
            const SizedBox(height: 6),
          if (plan == null) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                child: const Text('S\'abonner →',
                    style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 13)),
              ),
            ),
          ],
        ])),
        const SizedBox(width: 12),
        const Text('🚴', style: TextStyle(fontSize: 52)),
      ]),
    );
  }
}

class _CoachItem extends StatelessWidget {
  final Coach coach;
  final VoidCallback onTap;
  const _CoachItem({required this.coach, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 76, margin: const EdgeInsets.only(right: 14),
      child: Column(children: [
        Container(
          width: 60, height: 60,
          decoration: BoxDecoration(
              shape: BoxShape.circle, border: Border.all(color: AppColors.primary, width: 2)),
          child: ClipOval(child: CachedNetworkImage(imageUrl: coach.photoUrl, fit: BoxFit.cover,
              placeholder: (_, __) => Container(color: AppColors.border),
              errorWidget: (_, __, ___) => Container(color: AppColors.border,
                  child: Center(child: Text(coach.name[0], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 20, color: AppColors.primary)))))),
        ),
        const SizedBox(height: 6),
        Text(coach.name.split(' ').first, textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMain)),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.star, color: Color(0xFFFFB347), size: 11),
          Text(' ${coach.rating}', style: const TextStyle(fontSize: 9, color: AppColors.textSub)),
        ]),
      ]),
    ),
  );
}

class _BookingTile extends StatelessWidget {
  final Booking booking;
  final VoidCallback onCancel;
  final VoidCallback onRefresh;
  const _BookingTile({required this.booking, required this.onCancel, required this.onRefresh});
  @override
  Widget build(BuildContext context) {
    final canCancel = booking.canCancel;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: canCancel ? AppColors.warning.withOpacity(0.4) : AppColors.border)),
      child: Row(children: [
        Container(width: 44, height: 44,
          decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
          child: const Center(child: Text('🚲', style: TextStyle(fontSize: 22))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(booking.courseTitle, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textMain)),
          const SizedBox(height: 2),
          Text('${booking.dayLabel} · ${booking.time} · ${booking.room} · Bike ${booking.bikeNumber}',
              style: const TextStyle(fontSize: 11, color: AppColors.textSub)),
          if (canCancel) ...[
            const SizedBox(height: 3),
            Text('⏰ Annulable encore ${booking.cancelMinutesLeft} min',
                style: const TextStyle(fontSize: 10, color: AppColors.warning, fontWeight: FontWeight.w600)),
          ],
        ])),
        if (canCancel)
          GestureDetector(onTap: onCancel,
            child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: const Text('Annuler', style: TextStyle(color: AppColors.error, fontSize: 12, fontWeight: FontWeight.w600))))
        else
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: const Text('Confirmé', style: TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}

class _MiniCourseCard extends StatelessWidget {
  final SpinCourse course;
  final VoidCallback onTap;
  const _MiniCourseCard({required this.course, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final booked = AppData().userHasBookedCourse(course.id);
    Color lc = course.level == CourseLevel.debutant ? AppColors.success
             : course.level == CourseLevel.intermediaire ? const Color(0xFF06B6D4)
             : AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13),
            border: Border.all(color: booked ? AppColors.success.withOpacity(0.4) : AppColors.border)),
        child: Row(children: [
          Container(width: 6, height: 40, decoration: BoxDecoration(color: lc, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(course.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.textMain)),
            Text('${course.moment.emoji} ${course.time} · ${course.room} · ${course.coachName}',
                style: const TextStyle(fontSize: 11, color: AppColors.textSub)),
          ])),
          if (booked)
            const Icon(Icons.check_circle, color: AppColors.success, size: 20)
          else
            Text('${course.freeSpots} pl.', style: const TextStyle(fontSize: 11, color: AppColors.textSub, fontWeight: FontWeight.w600)),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, color: AppColors.textSub, size: 18),
        ]),
      ),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyBox({required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border)),
    child: Row(children: [
      Icon(icon, color: AppColors.textSub, size: 26),
      const SizedBox(width: 12),
      Expanded(child: Text(text, style: const TextStyle(color: AppColors.textSub, fontSize: 13))),
    ]),
  );
}

class _StudioBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.secondaryGrad,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: AppColors.secondary.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Spin Mafia Studio', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 4),
          const Text('4 salles · 20 bikes · 3 coachs\nCours matin & soir toute la semaine',
              style: TextStyle(color: Colors.white, fontSize: 12, height: 1.5)),
        ])),
        const Text('🏋️', style: TextStyle(fontSize: 40)),
      ]),
    );
  }
}

Route _route(Widget screen) =>
    MaterialPageRoute(builder: (_) => screen);
