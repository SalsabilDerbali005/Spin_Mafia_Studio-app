// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data/app_data.dart';
import '../widgets/shared_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _data = AppData();
  bool _notifBooking = true;
  bool _notifReminder = true;
  bool _notifPlaylist = false;
  bool _notifPlan = true;

  // edit profile
  late TextEditingController _nameCtrl;
  String _level = 'Débutant';

  @override
  void initState() {
    super.initState();
    final u = _data.currentUser;
    _nameCtrl = TextEditingController(text: u?.name ?? '');
    _level = u?.level ?? 'Débutant';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (_nameCtrl.text.trim().isEmpty) {
      showSnack(context, 'Le nom ne peut pas être vide.', error: true);
      return;
    }
    _data.currentUser?.name = _nameCtrl.text.trim();
    _data.currentUser?.level = _level;
    showSnack(context, '✅ Profil mis à jour !');
    setState(() {});
    // Signal au ProfileScreen de se rafraîchir
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final user = _data.currentUser;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Paramètres'),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ── Edit profile ─────────────────────────
          const Text('Modifier mon profil',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textMain)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Nom complet',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  hintText: 'Prénom Nom',
                  prefixIcon: Icon(Icons.person_outline,
                      color: AppColors.primary, size: 18),
                ),
              ),
              const SizedBox(height: 14),
              const Text('Niveau de pratique',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                  children: ['Débutant', 'Intermédiaire', 'Avancé'].map((l) {
                final sel = _level == l;
                return Expanded(
                    child: GestureDetector(
                  onTap: () => setState(() => _level = l),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: EdgeInsets.only(right: l != 'Avancé' ? 8 : 0),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: sel ? AppColors.primary : AppColors.border),
                    ),
                    child: Text(l,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: sel ? Colors.white : AppColors.textSub)),
                  ),
                ));
              }).toList()),
              const SizedBox(height: 14),
              GradientButton(
                  label: 'Enregistrer les modifications', onTap: _saveProfile),
            ]),
          ),
          const SizedBox(height: 24),

          // ── Notifications ────────────────────────
          const Text('Notifications',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textMain)),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border)),
            child: Column(children: [
              _switchTile(
                  'Confirmations de réservation',
                  _notifBooking,
                  (v) => setState(() => _notifBooking = v),
                  Icons.check_circle_outline,
                  AppColors.success),
              _divider(),
              _switchTile(
                  'Rappels de cours',
                  _notifReminder,
                  (v) => setState(() => _notifReminder = v),
                  Icons.alarm,
                  AppColors.warning),
              _divider(),
              _switchTile(
                  'Nouvelles playlists',
                  _notifPlaylist,
                  (v) => setState(() => _notifPlaylist = v),
                  Icons.music_note_outlined,
                  const Color(0xFF8B5CF6)),
              _divider(),
              _switchTile(
                  'Expiration abonnement',
                  _notifPlan,
                  (v) => setState(() => _notifPlan = v),
                  Icons.card_membership_outlined,
                  AppColors.secondary),
            ]),
          ),
          const SizedBox(height: 24),

          // ── About app ────────────────────────────
          const Text('À propos',
              style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textMain)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border)),
            child: Column(children: [
              _infoTile('Version', '1.0.0'),
              _divider(),
              _infoTile('Stockage', 'Mémoire locale uniquement'),
              _divider(),
              _infoTile('Base de données', 'Aucune — 100% local'),
              _divider(),
              _infoTile('Données utilisateurs', 'Non partagées'),
              _divider(),
              _infoTile('Studio', 'Spin Mafia Studio'),
              _divider(),
              _infoTile('Salles', '4 salles · 20 bikes chacune'),
              _divider(),
              _infoTile('Coachs', '3 professionnels certifiés'),
            ]),
          ),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _switchTile(String label, bool value, void Function(bool) onChanged,
      IconData icon, Color color) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppColors.primary,
      secondary: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 18),
      ),
      title: Text(label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
    );
  }

  Widget _infoTile(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label,
              style: const TextStyle(fontSize: 14, color: AppColors.textSub)),
          Text(value,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMain)),
        ]),
      );

  Widget _divider() => const Divider(
      height: 1, color: AppColors.border, indent: 16, endIndent: 16);
}
