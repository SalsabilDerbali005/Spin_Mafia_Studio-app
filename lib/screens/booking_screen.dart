// lib/screens/booking_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../widgets/shared_widgets.dart';

class BookingScreen extends StatefulWidget {
  final SpinCourse course;
  const BookingScreen({super.key, required this.course});
  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int? _selected;
  bool _loading = false;
  final _data = AppData();

  SpinCourse get _c => widget.course;

  Color get _lc {
    switch (_c.level) {
      case CourseLevel.debutant:      return AppColors.success;
      case CourseLevel.intermediaire: return const Color(0xFF06B6D4);
      case CourseLevel.avance:        return AppColors.primary;
    }
  }

  bool get _alreadyBooked => _data.userHasBookedCourse(_c.id);

  Future<void> _confirm() async {
    if (_selected == null) { showSnack(context, 'Choisissez un bike', error: true); return; }
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 600));
    final err = _data.bookBike(_c.id, _selected!);
    setState(() => _loading = false);
    if (err == null) {
      _showSuccess();
    } else {
      showSnack(context, err, error: true);
    }
  }

  void _showSuccess() {
    showDialog(
      context: context, barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        contentPadding: const EdgeInsets.all(28),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 72, height: 72,
            decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 44)),
          const SizedBox(height: 16),
          const Text('Réservé ! 🎉',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.textMain),
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text('Bike $_selected · ${_c.room}',
              style: const TextStyle(color: AppColors.textSub, fontSize: 14), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warning.withOpacity(0.08), borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.warning.withOpacity(0.3)),
            ),
            child: const Row(children: [
              Icon(Icons.timer_outlined, size: 16, color: AppColors.warning),
              SizedBox(width: 8),
              Expanded(child: Text('Annulable dans les 5 premières minutes depuis l\'accueil.',
                  style: TextStyle(fontSize: 12, color: AppColors.warning))),
            ]),
          ),
          const SizedBox(height: 20),
          GradientButton(label: 'Parfait !', onTap: () {
            Navigator.pop(context); // close dialog
            Navigator.pop(context); // back to planning
          }),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(slivers: [
        // Hero
        SliverAppBar(
          expandedHeight: 240, pinned: true, backgroundColor: AppColors.bg,
          leading: GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.arrow_back, color: AppColors.textMain)),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(fit: StackFit.expand, children: [
              CachedNetworkImage(imageUrl: _c.imageUrl, fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: AppColors.border)),
              Container(decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.transparent, AppColors.bg]))),
            ]),
          ),
        ),

        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

              // Title + badges
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Expanded(child: Text(_c.title,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textMain))),
                MomentBadge(moment: _c.moment),
              ]),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                LevelBadge(level: _c.level),
                InfoChip(icon: Icons.access_time_outlined, label: _c.time),
                InfoChip(icon: Icons.person_outline, label: _c.coachName),
                InfoChip(icon: Icons.meeting_room_outlined, label: _c.room),
                InfoChip(icon: Icons.timer_outlined, label: '${_c.durationMin} min'),
                InfoChip(icon: Icons.directions_bike_outlined, label: '${_c.freeSpots} places'),
              ]),
              const SizedBox(height: 16),

              // Description
              Text(_c.description,
                  style: const TextStyle(color: AppColors.textSub, fontSize: 13, height: 1.6)),
              const SizedBox(height: 12),

              // Playlist theme
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.25)),
                ),
                child: Row(children: [
                  const Text('🎵', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Playlist du cours', style: TextStyle(fontSize: 10, color: AppColors.textSub, fontWeight: FontWeight.w600)),
                    Text(_c.playlistTheme, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textMain)),
                  ])),
                ]),
              ),
              const SizedBox(height: 24),

              // Already booked
              if (_alreadyBooked)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.success.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.success.withOpacity(0.3))),
                  child: const Row(children: [
                    Icon(Icons.check_circle, color: AppColors.success),
                    SizedBox(width: 10),
                    Expanded(child: Text('Vous avez déjà réservé ce cours.',
                        style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.success))),
                  ]),
                )
              else ...[
                // Bike grid
                const Text('Choisissez votre bike',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textMain)),
                const SizedBox(height: 8),

                // Legend
                Row(children: [
                  _legend(Colors.white, AppColors.border, 'Libre'),
                  const SizedBox(width: 14),
                  _legend(AppColors.error.withOpacity(0.12), AppColors.error.withOpacity(0.3), 'Occupé'),
                  const SizedBox(width: 14),
                  _legend(_lc.withOpacity(0.15), _lc, 'Sélectionné'),
                ]),
                const SizedBox(height: 14),

                // 5 rows × 4 bikes = 20
                GridView.builder(
                  shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.05),
                  itemCount: _c.totalBikes,
                  itemBuilder: (_, i) {
                    final num = i + 1;
                    final isOccupied = !_c.isBikeFree(num);
                    final isSel = _selected == num;
                    return GestureDetector(
                      onTap: isOccupied ? null : () => setState(() => _selected = num),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        decoration: BoxDecoration(
                          color: isSel ? _lc.withOpacity(0.15)
                               : isOccupied ? AppColors.error.withOpacity(0.08)
                               : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSel ? _lc : isOccupied ? AppColors.error.withOpacity(0.25) : AppColors.border,
                            width: isSel ? 2 : 1,
                          ),
                        ),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text(isOccupied ? '🔒' : isSel ? '✅' : '🚲',
                              style: const TextStyle(fontSize: 20)),
                          const SizedBox(height: 2),
                          Text('$num', style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700,
                            color: isSel ? _lc : isOccupied ? AppColors.textSub : AppColors.textMain,
                          )),
                        ]),
                      ),
                    );
                  },
                ),
              ],
            ]),
          ),
        ),
      ]),

      // Bottom CTA
      bottomSheet: _alreadyBooked ? null : Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        decoration: BoxDecoration(color: Colors.white,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07), blurRadius: 12, offset: const Offset(0, -4))]),
        child: GradientButton(
          label: _selected != null ? 'Réserver Bike $_selected' : 'Sélectionner un bike',
          onTap: _selected != null ? _confirm : null,
          loading: _loading,
          icon: Icons.bike_scooter_outlined,
        ),
      ),
    );
  }

  Widget _legend(Color bg, Color border, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 16, height: 16,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(4),
            border: Border.all(color: border))),
    const SizedBox(width: 5),
    Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSub)),
  ]);
}
