
class AppUser {
  final String id;
  String name;
  String email;
  final String password;
  String level;
  String? planId;
  DateTime? planExpiry;
  final DateTime registeredAt;
  List<String> likedPlaylists;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.level,
    this.planId,
    this.planExpiry,
    required this.registeredAt,
    List<String>? likedPlaylists,
  }) : likedPlaylists = likedPlaylists ?? [];

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }

  bool get hasPlan =>
      planId != null && planExpiry != null && planExpiry!.isAfter(DateTime.now());
}


class Coach {
  final String id;
  final String name;
  final String photoUrl;
  final String specialty;
  final String bio;
  final double rating;
  final List<String> certifications;
  final int yearsExperience;

  const Coach({
    required this.id,
    required this.name,
    required this.photoUrl,
    required this.specialty,
    required this.bio,
    required this.rating,
    required this.certifications,
    required this.yearsExperience,
  });
}


enum CourseLevel { debutant, intermediaire, avance }

extension CourseLevelExt on CourseLevel {
  String get label {
    switch (this) {
      case CourseLevel.debutant:      return 'Débutant';
      case CourseLevel.intermediaire: return 'Intermédiaire';
      case CourseLevel.avance:        return 'Avancé';
    }
  }
  String get emoji {
    switch (this) {
      case CourseLevel.debutant:      return '🟢';
      case CourseLevel.intermediaire: return '🟡';
      case CourseLevel.avance:        return '🔴';
    }
  }
}

enum CourseMoment { matin, soir }

extension CourseMomentExt on CourseMoment {
  String get label => this == CourseMoment.matin ? 'Matin' : 'Soir';
  String get emoji => this == CourseMoment.matin ? '🌅' : '🌙';
}

class SpinCourse {
  final String id;
  final CourseLevel level;
  final CourseMoment moment;
  final String coachId;
  final String coachName;
  final String room;
  final String time;
  final int dayIndex;
  final String dayLabel;
  final int durationMin;
  final String description;
  final String imageUrl;
  final String playlistTheme;
  final int totalBikes;
  final List<int> reservedBikes;

  SpinCourse({
    required this.id,
    required this.level,
    required this.moment,
    required this.coachId,
    required this.coachName,
    required this.room,
    required this.time,
    required this.dayIndex,
    required this.dayLabel,
    required this.durationMin,
    required this.description,
    required this.imageUrl,
    required this.playlistTheme,
    this.totalBikes = 20,
    List<int>? reservedBikes,
  }) : reservedBikes = reservedBikes ?? [];

  String get title    => 'Spinning ${level.label}';
  bool   get isFull   => reservedBikes.length >= totalBikes;
  int    get freeSpots => totalBikes - reservedBikes.length;
  bool isBikeFree(int n) => !reservedBikes.contains(n);
  List<int> get allBikes => List.generate(totalBikes, (i) => i + 1);
}


enum BookingStatus { confirmed, cancelled, completed }

class Booking {
  final String id;
  final String courseId;
  final String courseTitle;
  final String userId;
  final int bikeNumber;
  final DateTime bookedAt;
  final String dayLabel;
  final String time;
  final String room;
  final CourseLevel level;
  BookingStatus status;

  Booking({
    required this.id,
    required this.courseId,
    required this.courseTitle,
    required this.userId,
    required this.bikeNumber,
    required this.bookedAt,
    required this.dayLabel,
    required this.time,
    required this.room,
    required this.level,
    this.status = BookingStatus.confirmed,
  });

  bool get isActive    => status == BookingStatus.confirmed;
  bool get isCancelled => status == BookingStatus.cancelled;

  bool get canCancel {
    if (status != BookingStatus.confirmed) return false;
    return DateTime.now().difference(bookedAt).inMinutes < 5;
  }

  int get cancelMinutesLeft {
    final diff = 5 - DateTime.now().difference(bookedAt).inMinutes;
    return diff.clamp(0, 5);
  }
}


class Plan {
  final String id;
  final String name;
  final double price;
  final String period;
  final List<String> features;
  final bool isPopular;
  final String badge;

  const Plan({
    required this.id,
    required this.name,
    required this.price,
    required this.period,
    required this.features,
    this.isPopular = false,
    this.badge = '',
  });
}


class Playlist {
  final String id;
  String title;
  final String authorId;
  final String authorName;
  final CourseLevel level;
  final List<String> songs;
  final DateTime createdAt;
  int likes;
  List<String> likedByUserIds;

  Playlist({
    required this.id,
    required this.title,
    required this.authorId,
    required this.authorName,
    required this.level,
    required this.songs,
    required this.createdAt,
    this.likes = 0,
    List<String>? likedByUserIds,
  }) : likedByUserIds = likedByUserIds ?? [];

  bool isLikedBy(String userId) => likedByUserIds.contains(userId);
}


enum NotifType { booking, cancellation, reminder, planExpiry, welcome, playlist }

class AppNotification {
  final String id;
  final String title;
  final String body;
  final NotifType type;
  final DateTime createdAt;
  bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
  });
}
