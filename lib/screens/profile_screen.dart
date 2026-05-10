// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../widgets/shared_widgets.dart';
import 'payment_screen.dart';
import 'my_bookings_screen.dart';
import 'notifications_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _data = AppData();

  @override
  Widget build(BuildContext context) {
    final user = _data.currentUser;
    final plan = user?.planId != null ? _data.planById(user!.planId!) : null;
    final active = _data.myActiveBookings;
    final allBk  = _data.myAllBookings;
    final myPl   = _data.playlists.where((p) => p.authorId == user?.id).length;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // ── Profile Header ──────────────────────
            Row(children: [
              UserAvatar(initials: user?.initials ?? 'U', size: 64),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user?.name ?? '—',
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.textMain)),
                Text(user?.email ?? '—',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSub)),
                const SizedBox(height: 6),
                Row(children: [
                  _levelChip(user?.level ?? 'Débutant'),
                  if (plan != null) ...[
                    const SizedBox(width: 8),
                    _planChip(plan.name),
                  ],
                ]),
              ])),
            ]),
            const SizedBox(height: 20),

            // ── Stats row ───────────────────────────
            Row(children: [
              StatCard(value: '${allBk.length}', label: 'Séances\ntotales', emoji: '🚴'),
              const SizedBox(width: 10),
              StatCard(value: '${active.length}', label: 'Réservations\nactives', emoji: '🎫'),
              const SizedBox(width: 10),
              StatCard(value: '$myPl', label: 'Mes\nplaylists', emoji: '🎵'),
            ]),
            const SizedBox(height: 20),

            // ── Abonnement ──────────────────────────
            const SectionHeader(title: 'Mon abonnement'),
            const SizedBox(height: 10),
            _SubscriptionCard(plan: plan, user: user,
                onTap: () => Navigator.push(context, _r(const PaymentScreen())).then((_) => setState(() {}))),
            const SizedBox(height: 20),

            // ── Menu ────────────────────────────────
            const SectionHeader(title: 'Mon compte'),
            const SizedBox(height: 10),
            _MenuSection(items: [
              _MenuRow(Icons.calendar_month_outlined, 'Mes réservations', AppColors.primary,
                  () => Navigator.push(context, _r(const MyBookingsScreen())).then((_) => setState(() {}))),
              _MenuRow(Icons.notifications_outlined, 'Notifications',
                  const Color(0xFF8B5CF6),
                  () => Navigator.push(context, _r(const NotificationsScreen())).then((_) => setState(() {})),
                  badge: _data.unreadNotifCount),
              _MenuRow(Icons.settings_outlined, 'Paramètres', AppColors.textSub,
                  () => Navigator.push(context, _r(const SettingsScreen())).then((_) => setState(() {}))),
            ]),
            const SizedBox(height: 20),

            // ── Studio info ─────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Text('🏋️', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  const Text('Spin Mafia Studio',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: AppColors.textMain)),
                ]),
                const SizedBox(height: 12),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 10),
                _infoRow('📍', '4 salles de spinning équipées'),
                _infoRow('🚲', '20 bikes numérotés par salle'),
                _infoRow('👥', '3 coachs professionnels certifiés'),
                _infoRow('🕐', 'Cours matin & soir — 7j/7'),
                _infoRow('🎵', 'Playlists communauté partagées'),
                _infoRow('⏰', 'Annulation gratuite dans les 5 min'),
              ]),
            ),
            const SizedBox(height: 20),

            // ── Logout ──────────────────────────────
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmLogout(context),
                icon: const Icon(Icons.logout, size: 18),
                label: const Text('Se déconnecter', style: TextStyle(fontWeight: FontWeight.w700)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Center(child: Text('Spin Mafia Studio v1.0.0 · Aucune BDD externe',
                style: TextStyle(fontSize: 10, color: AppColors.textSub))),
            const SizedBox(height: 24),
          ]),
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext ctx) {
    showDialog(context: ctx, builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Text('Se déconnecter ?', style: TextStyle(fontWeight: FontWeight.w800)),
      content: const Text('Vous serez redirigé vers la page de connexion.',
          style: TextStyle(color: AppColors.textSub)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler', style: TextStyle(color: AppColors.textSub))),
        ElevatedButton(
          onPressed: () {
            _data.logout();
            Navigator.pushNamedAndRemoveUntil(ctx, '/login', (_) => false);
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          child: const Text('Déconnexion'),
        ),
      ],
    ));
  }

  Widget _levelChip(String level) {
    final color = level == 'Débutant' ? AppColors.success
                : level == 'Intermédiaire' ? const Color(0xFF06B6D4)
                : AppColors.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3))),
      child: Text(level, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }

  Widget _planChip(String name) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.15), borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.accent.withOpacity(0.3))),
    child: Text('⭐ $name', style: const TextStyle(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w700)),
  );

  Widget _infoRow(String emoji, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Text(emoji, style: const TextStyle(fontSize: 15)),
      const SizedBox(width: 10),
      Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textSub)),
    ]),
  );

  Route _r(Widget w) => MaterialPageRoute(builder: (_) => w);
}

// ── Sub-widgets ──────────────────────────────────

class _SubscriptionCard extends StatelessWidget {
  final Plan? plan;
  final AppUser? user;
  final VoidCallback onTap;
  const _SubscriptionCard({this.plan, this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: plan != null ? AppColors.secondary.withOpacity(0.4) : AppColors.border),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
                gradient: plan != null ? AppColors.secondaryGrad
                    : const LinearGradient(colors: [Color(0xFFE0E0E0), Color(0xFFBDBDBD)]),
                borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.card_membership, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(plan != null ? 'Plan ${plan!.name}' : 'Aucun abonnement',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.textMain)),
            const SizedBox(height: 2),
            Text(
              plan != null
                  ? 'Expire le ${user!.planExpiry!.day.toString().padLeft(2,'0')}/${user!.planExpiry!.month.toString().padLeft(2,'0')}/${user!.planExpiry!.year}'
                  : 'Appuyez pour choisir une formule',
              style: const TextStyle(fontSize: 12, color: AppColors.textSub),
            ),
            if (plan != null) ...[
              const SizedBox(height: 6),
              Text('${plan!.price.toStringAsFixed(2)} € / ${plan!.period}',
                  style: const TextStyle(fontSize: 12, color: AppColors.secondary, fontWeight: FontWeight.w600)),
            ],
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
                gradient: AppColors.primaryGrad, borderRadius: BorderRadius.circular(10)),
              child: Text(plan != null ? 'Renouveler' : 'Choisir',
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),

          ),
        ]),
      ),
    );
  }
}

class _MenuSection extends StatelessWidget {
  final List<_MenuRow> items;
  const _MenuSection({required this.items});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2))]),
    child: Column(children: items.asMap().entries.map((e) => Column(children: [
      ListTile(
        leading: Container(width: 38, height: 38,
            decoration: BoxDecoration(color: e.value.iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(e.value.icon, color: e.value.iconColor, size: 20)),
        title: Text(e.value.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if ((e.value.badge ?? 0) > 0)
            Container(width: 20, height: 20, margin: const EdgeInsets.only(right: 6),
                decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle),
                child: Center(child: Text('${e.value.badge}',
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)))),
          const Icon(Icons.chevron_right, color: AppColors.textSub, size: 18),
        ]),
        onTap: e.value.onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      if (e.key < items.length - 1)
        Divider(height: 1, color: AppColors.border, indent: 16, endIndent: 16),
    ])).toList()),
  );
}

class _MenuRow {
  final IconData icon;
  final String label;
  final Color iconColor;
  final VoidCallback onTap;
  final int? badge;
  const _MenuRow(this.icon, this.label, this.iconColor, this.onTap, {this.badge});
}
