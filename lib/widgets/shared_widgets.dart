

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';


class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final IconData? icon;

  const GradientButton({
    super.key,
    required this.label,
    this.onTap,
    this.loading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: loading ? null : onTap,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          gradient: onTap == null
              ? const LinearGradient(colors: [Color(0xFFB0B0C0), Color(0xFF9090A0)])
              : AppColors.primaryGrad,
          borderRadius: BorderRadius.circular(14),
          boxShadow: onTap != null
              ? [BoxShadow(color: AppColors.primary.withOpacity(0.35), blurRadius: 12, offset: const Offset(0, 5))]
              : [],
        ),
        child: Center(
          child: loading
              ? const SizedBox(
                  width: 22, height: 22,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[Icon(icon, color: Colors.white, size: 18), const SizedBox(width: 8)],
                    Text(label, style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                  ],
                ),
        ),
      ),
    );
  }
}


class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(
            fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textMain)),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            child: Text(actionLabel!,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
          ),
      ],
    );
  }
}


class LevelBadge extends StatelessWidget {
  final CourseLevel level;
  final bool small;

  const LevelBadge({super.key, required this.level, this.small = false});

  Color get _color {
    switch (level) {
      case CourseLevel.debutant:      return AppColors.success;
      case CourseLevel.intermediaire: return const Color(0xFF06B6D4);
      case CourseLevel.avance:        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 8 : 10, vertical: small ? 3 : 5),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _color.withOpacity(0.3)),
      ),
      child: Text(
        '${level.emoji} ${level.label}',
        style: TextStyle(
          color: _color,
          fontSize: small ? 10 : 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}


class MomentBadge extends StatelessWidget {
  final CourseMoment moment;
  const MomentBadge({super.key, required this.moment});

  @override
  Widget build(BuildContext context) {
    final isMatin = moment == CourseMoment.matin;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isMatin ? const Color(0xFFFFF9C4) : const Color(0xFF1E1E3F),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '${moment.emoji} ${moment.label}',
        style: TextStyle(
          fontSize: 11, fontWeight: FontWeight.w600,
          color: isMatin ? const Color(0xFFB45309) : Colors.white,
        ),
      ),
    );
  }
}


class InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const InfoChip({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textMain)),
        ],
      ),
    );
  }
}


class EmptyState extends StatelessWidget {
  final String emoji;
  final String message;
  final String? subMessage;

  const EmptyState({super.key, required this.emoji, required this.message, this.subMessage});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 52)),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: AppColors.textSub, fontWeight: FontWeight.w500)),
            if (subMessage != null) ...[
              const SizedBox(height: 6),
              Text(subMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: AppColors.textSub)),
            ],
          ],
        ),
      ),
    );
  }
}


void showSnack(BuildContext context, String message, {bool error = false, bool warn = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
    backgroundColor: error ? AppColors.error : warn ? AppColors.warning : AppColors.success,
    behavior: SnackBarBehavior.floating,
    duration: const Duration(seconds: 3),
    margin: const EdgeInsets.all(12),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  ));
}


class UserAvatar extends StatelessWidget {
  final String initials;
  final double size;

  const UserAvatar({super.key, required this.initials, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGrad,
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Center(
        child: Text(initials,
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.w800, fontSize: size * 0.36)),
      ),
    );
  }
}


class StatCard extends StatelessWidget {
  final String value;
  final String label;
  final String emoji;

  const StatCard({super.key, required this.value, required this.label, required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 4),
            Text(value,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textMain)),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, color: AppColors.textSub)),
          ],
        ),
      ),
    );
  }
}
