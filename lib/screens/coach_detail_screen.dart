// lib/screens/coach_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../data/app_data.dart';
import '../widgets/shared_widgets.dart';
import 'booking_screen.dart';

class CoachDetailScreen extends StatelessWidget {
  final Coach coach;
  const CoachDetailScreen({super.key, required this.coach});

  @override
  Widget build(BuildContext context) {
    final courses = AppData().courses.where((c) => c.coachId == coach.id).take(6).toList();
    courses.sort((a, b) => a.dayIndex.compareTo(b.dayIndex));

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          // ── Hero ──────────────────────────────
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.primary,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.85), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.arrow_back, color: AppColors.textMain),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(fit: StackFit.expand, children: [
                CachedNetworkImage(
                  imageUrl: coach.photoUrl, fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: AppColors.primary),
                  errorWidget: (_, __, ___) => Container(
                    color: AppColors.primary,
                    child: Center(child: Text(coach.name[0],
                        style: const TextStyle(color: Colors.white, fontSize: 72, fontWeight: FontWeight.w900))),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withOpacity(0.7)]),
                  ),
                ),
                Positioned(
                  bottom: 20, left: 20, right: 20,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(coach.name,
                        style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 4),
                    Text('Spécialité : ${coach.specialty}',
                        style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13)),
                    const SizedBox(height: 8),
                    Row(children: [
                      const Icon(Icons.star, color: Color(0xFFFFD700), size: 16),
                      Text(' ${coach.rating}  ·  ${coach.yearsExperience} ans d\'expérience',
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                    ]),
                  ]),
                ),
              ]),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                // Bio
                const Text('À propos', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textMain)),
                const SizedBox(height: 8),
                Text(coach.bio, style: const TextStyle(color: AppColors.textSub, fontSize: 14, height: 1.6)),
                const SizedBox(height: 20),

                // Certifications
                const Text('Certifications', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textMain)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8,
                  children: coach.certifications.map((c) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.primary.withOpacity(0.25)),
                    ),
                    child: Text(c, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                  )).toList(),
                ),
                const SizedBox(height: 20),

                // Courses this coach gives
                const Text('Ses cours cette semaine',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textMain)),
                const SizedBox(height: 12),
                if (courses.isEmpty)
                  const EmptyState(emoji: '📅', message: 'Aucun cours cette semaine')
                else
                  ...courses.map((c) => _CourseLine(course: c, onTap: () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => BookingScreen(course: c)));
                  })),

                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _CourseLine extends StatelessWidget {
  final SpinCourse course;
  final VoidCallback onTap;
  const _CourseLine({required this.course, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border)),
        child: Row(children: [
          MomentBadge(moment: course.moment),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(course.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            Text('${course.dayLabel} · ${course.time} · ${course.room}',
                style: const TextStyle(fontSize: 11, color: AppColors.textSub)),
          ])),
          LevelBadge(level: course.level, small: true),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right, color: AppColors.textSub, size: 18),
        ]),
      ),
    );
  }
}
