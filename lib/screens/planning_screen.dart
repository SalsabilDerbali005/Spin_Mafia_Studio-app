// lib/screens/planning_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../widgets/shared_widgets.dart';
import 'booking_screen.dart';

class PlanningScreen extends StatefulWidget {
  const PlanningScreen({super.key});
  @override
  State<PlanningScreen> createState() => _PlanningScreenState();
}

class _PlanningScreenState extends State<PlanningScreen> {
  int _selectedDay = DateTime.now().weekday - 1;
  String _filter = 'Tous';

  static const _days = [
    {'s': 'Lun', 'f': 'Lundi'},
    {'s': 'Mar', 'f': 'Mardi'},
    {'s': 'Mer', 'f': 'Mercredi'},
    {'s': 'Jeu', 'f': 'Jeudi'},
    {'s': 'Ven', 'f': 'Vendredi'},
    {'s': 'Sam', 'f': 'Samedi'},
    {'s': 'Dim', 'f': 'Dimanche'},
  ];

  List<SpinCourse> get _filtered {
    var list = AppData().coursesForDay(_selectedDay);
    if (_filter == 'Matin') list = list.where((c) => c.moment == CourseMoment.matin).toList();
    if (_filter == 'Soir')  list = list.where((c) => c.moment == CourseMoment.soir).toList();
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Planning', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textMain)),
                Text('${_days[_selectedDay]['f']} · ${now.day}/${now.month}/${now.year}',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSub)),
              ]),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGrad,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('${_filtered.length} cours',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
          const SizedBox(height: 14),

          // Day selector
          SizedBox(
            height: 78,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: 7,
              itemBuilder: (ctx, i) {
                final sel = i == _selectedDay;
                final date = now.add(Duration(days: i - (_selectedDay)));
                final hasCourse = AppData().coursesForDay(i).isNotEmpty;
                final hasBooking = AppData().courses
                    .where((c) => c.dayIndex == i)
                    .any((c) => AppData().userHasBookedCourse(c.id));
                return GestureDetector(
                  onTap: () => setState(() => _selectedDay = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 56, margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      gradient: sel ? AppColors.primaryGrad : null,
                      color: sel ? null : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: sel ? Colors.transparent
                            : hasCourse ? AppColors.primary.withOpacity(0.3)
                            : AppColors.border,
                      ),
                      boxShadow: sel ? [BoxShadow(color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 10, offset: const Offset(0, 4))] : [],
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(_days[i]['s']!, style: TextStyle(
                          fontSize: 10, fontWeight: FontWeight.w700,
                          color: sel ? Colors.white70 : AppColors.textSub)),
                      const SizedBox(height: 2),
                      Text('${date.day}', style: TextStyle(
                          fontSize: 19, fontWeight: FontWeight.w800,
                          color: sel ? Colors.white : AppColors.textMain)),
                      const SizedBox(height: 2),
                      if (hasBooking)
                        Container(width: 6, height: 6,
                            decoration: BoxDecoration(
                                color: sel ? Colors.white : AppColors.success, shape: BoxShape.circle))
                      else if (hasCourse)
                        Container(width: 6, height: 6,
                            decoration: BoxDecoration(
                                color: sel ? Colors.white54 : AppColors.primary.withOpacity(0.4),
                                shape: BoxShape.circle))
                      else
                        const SizedBox(height: 6),
                    ]),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),

          // Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              {'label': 'Tous',     'key': 'Tous'},
              {'label': 'Matin 🌅', 'key': 'Matin'},
              {'label': 'Soir 🌙',  'key': 'Soir'},
            ].map((f) {
              final key = f['key']!;
              final label = f['label']!;
              final active = _filter == key;
              return GestureDetector(
                onTap: () => setState(() => _filter = key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: active ? AppColors.primary : AppColors.border),
                  ),
                  child: Text(label, style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600,
                      color: active ? Colors.white : AppColors.textSub)),
                ),
              );
            }).toList()),
          ),
          const SizedBox(height: 10),

          // Course list
          Expanded(
            child: _filtered.isEmpty
                ? const EmptyState(emoji: '🚴', message: 'Aucun cours ce jour',
                    subMessage: 'Essayez un autre jour ou filtre.')
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: _filtered.length,
                    itemBuilder: (ctx, i) => _PlanningCard(
                      course: _filtered[i],
                      onTap: () async {
                        await Navigator.push(context,
                            MaterialPageRoute(builder: (_) => BookingScreen(course: _filtered[i])));
                        setState(() {});
                      },
                    ),
                  ),
          ),
        ]),
      ),
    );
  }
}

class _PlanningCard extends StatelessWidget {
  final SpinCourse course;
  final VoidCallback onTap;
  const _PlanningCard({required this.course, required this.onTap});

  Color get _lc {
    switch (course.level) {
      case CourseLevel.debutant:      return AppColors.success;
      case CourseLevel.intermediaire: return const Color(0xFF06B6D4);
      case CourseLevel.avance:        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final booked = AppData().userHasBookedCourse(course.id);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: booked ? AppColors.success.withOpacity(0.4) : AppColors.border),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        child: Column(children: [
          // Image banner
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: Stack(children: [
              CachedNetworkImage(imageUrl: course.imageUrl,
                  height: 110, width: double.infinity, fit: BoxFit.cover,
                  placeholder: (_, __) => Container(height: 110, color: AppColors.border),
                  errorWidget: (_, __, ___) => Container(height: 110, color: AppColors.border)),
              Container(height: 110,
                  decoration: BoxDecoration(gradient: LinearGradient(
                      begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withOpacity(0.55)]))),
              Positioned(top: 10, left: 10, child: LevelBadge(level: course.level)),
              Positioned(top: 10, right: 10, child: MomentBadge(moment: course.moment)),
              if (booked)
                Positioned(bottom: 10, right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(8)),
                      child: const Text('✓ Réservé', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                    )),
              Positioned(bottom: 10, left: 12,
                  child: Text(course.title,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800))),
            ]),
          ),

          // Info row
          Padding(
            padding: const EdgeInsets.all(13),
            child: Column(children: [
              Row(children: [
                Text(course.time, style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w900, color: _lc)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(course.coachName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textMain)),
                  Text(course.room, style: const TextStyle(fontSize: 11, color: AppColors.textSub)),
                ])),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('${course.freeSpots}/${course.totalBikes}',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700,
                          color: course.isFull ? AppColors.error : AppColors.success)),
                  const Text('places libres', style: TextStyle(fontSize: 9, color: AppColors.textSub)),
                ]),
              ]),
              const SizedBox(height: 8),
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: course.reservedBikes.length / course.totalBikes,
                  minHeight: 5,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation(
                      course.isFull ? AppColors.error : _lc),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
