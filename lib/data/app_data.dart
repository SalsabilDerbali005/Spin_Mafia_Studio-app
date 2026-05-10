
import '../models/models.dart';

class AppData {
  static final AppData _i = AppData._();
  factory AppData() => _i;
  AppData._() { _init(); }

  // ══ MUTABLE STATE ═════════════════════════
  AppUser? currentUser;
  final List<AppUser>         users         = [];
  final List<Booking>         bookings      = [];
  final List<Playlist>        playlists     = [];
  final List<AppNotification> notifications = [];

  // ══ STATIC DATA ═══════════════════════════
  late final List<Coach>      coaches;
  late final List<Plan>       plans;
  late final List<SpinCourse> courses;

  // ══════════════════════════════════════════
  void _init() {
    _buildCoaches();
    _buildPlans();
    _buildCourses();
    _buildPlaylists();
    _buildDemoUser();
  }

  // ── COACHES (exactly 3) ───────────────────
  void _buildCoaches() {
    coaches = [
      const Coach(
        id: 'c1', name: 'Med Khalil Tlili',
        photoUrl: 'https://res.cloudinary.com/dzdzcchas/image/upload/v1778075851/WhatsApp_Image_2026-05-04_at_18.03.37_vul4xb.jpg',
        specialty: 'Avancé',
        bio: 'Ex-cycliste professionnel reconverti en coach. Spécialiste des séances haute '
            'intensité, il pousse chaque rider à dépasser ses limites en toute sécurité.',
        rating: 4.9,
        certifications: ['Spinning Level 1', 'Certified Personal Trainer', 'First Aid'],
        yearsExperience: 3,
      ),
      const Coach(
        id: 'c2', name: 'Yassin Bdiri',
        photoUrl: 'https://res.cloudinary.com/dzdzcchas/image/upload/v1777914471/WhatsApp_Image_2026-05-04_at_18.07.26_iwlhj1.jpg',
        specialty: 'Intermédiaire',
        bio: 'Coach certifié depuis 6 ans. Passionné par l\'accompagnement des débutants. '
            'Il crée une atmosphère bienveillante et motivante dans chaque séance.'
        ,
        rating:4.9 ,
        certifications: ['Spinning Level 3', 'Sports Science Degree', 'Elite Cycling Coach'],
        yearsExperience: 6,
      ),
      const Coach(
        id: 'c3', name: 'Salsabil Derbali',
        photoUrl: 'https://res.cloudinary.com/dzdzcchas/image/upload/v1778075708/WhatsApp_Image_2026-05-04_at_17.58.32_iu8xhg.jpg',
        specialty: 'Débutante',
        bio: 'DJ et coach, Salsabil transforme chaque séance en expérience musicale unique. '
             'Ses cours intermédiaires sont réputés pour leur ambiance électrisante.',
        rating: 4.7,
        certifications: ['Spinning Level 2', 'Nutrition Basics', 'DJ / Music Production'],
        yearsExperience: 5,
      ),
    ];
  }

  // ── PLANS ─────────────────────────────────
  void _buildPlans() {
    plans = const [
      Plan(
        id: 'starter', name: 'Starter', price: 100, period: 'mois',
        features: [
          '4 cours / mois',
          '1 salle au choix',
          'Réservation bike',
          'Accès planning',
        ],
      ),
      Plan(
        id: 'pro', name: 'Pro', price: 150, period: 'mois',
        isPopular: true, badge: 'POPULAIRE',
        features: [
          'Cours illimités',
          '4 salles disponibles',
          'Réservation prioritaire',
          'Accès playlists communauté',
          'Notifications rappels',
        ],
      ),
      Plan(
        id: 'elite', name: 'Elite', price: 200, period: 'mois',
        badge: 'MEILLEURE OFFRE',
        features: [
          'Tout du plan Pro',
          'Coach dédié personnel',
          'Accès 7j/7 · 6h–22h',
          'Bilan mensuel de performance',
          'Invitations événements VIP',
        ],
      ),
    ];
  }

  // ── COURSES ───────────────────────────────
  void _buildCourses() {
    const days = ['Lundi','Mardi','Mercredi','Jeudi','Vendredi','Samedi','Dimanche'];
    const rooms = ['Salle 1','Salle 2','Salle 3','Salle 4'];

    const images = {
      'debutant':      'https://res.cloudinary.com/dzdzcchas/image/upload/v1777914605/M_M_Fitness_Clubs_Stand_Out_with_high-quality_mmvqjx.jpg',
      'intermediaire': 'https://res.cloudinary.com/dzdzcchas/image/upload/v1777914607/t%C3%A9l%C3%A9chargement_28_ayv2mt.jpg',
      'avance':        'https://res.cloudinary.com/dzdzcchas/image/upload/v1777914608/Homepage_-_Rocycle_o0sxfi.jpg',
    };

    const descs = {
      'debutant':
          'Cours doux et progressif pour découvrir le spinning en confiance. '
          'Résistance légère, rythme adapté, coach toujours disponible.',
      'intermediaire':
          'Séance rhythmée avec variations de résistance et d\'allure. '
          'Parfaite pour consolider votre technique et progresser.',
      'avance':
          'Séance haute intensité avec intervalles exigeants et résistance maximale. '
          'Réservée aux riders expérimentés cherchant à se dépasser.',
    };

    const playlists = {
      'debutant_matin':      'Pop Énergie Matin 🌅',
      'debutant_soir':       'Chill Groove Soir 🌙',
      'intermediaire_matin': 'House Vibes 🎵',
      'intermediaire_soir':  'R&B Power 🎶',
      'avance_matin':        'Techno Boost ⚡',
      'avance_soir':         'EDM Storm 🔥',
    };

    const coachMap = {
      CourseLevel.debutant:      'c1',
      CourseLevel.intermediaire: 'c3',
      CourseLevel.avance:        'c2',
    };
    const coachNameMap = {
      CourseLevel.debutant:      'Salsabil Derbali',
      CourseLevel.intermediaire: 'Yassin Bdiri',
      CourseLevel.avance:        'Med khalil tlili',
    };

    const timesMatin = {
      CourseLevel.debutant:      '07:00',
      CourseLevel.intermediaire: '08:00',
      CourseLevel.avance:        '09:00',
    };
    const timesSoir = {
      CourseLevel.debutant:      '18:00',
      CourseLevel.intermediaire: '19:00',
      CourseLevel.avance:        '20:00',
    };

    courses = [];
    int idx = 0;

    for (int d = 0; d < 7; d++) {
      int roomIdx = d % 4;
      for (final lvl in CourseLevel.values) {
        final key = lvl.name; // 'debutant' | 'intermediaire' | 'avance'

        // Morning
        courses.add(SpinCourse(
          id: 'c_${d}_${key}_m',
          level: lvl,
          moment: CourseMoment.matin,
          coachId: coachMap[lvl]!,
          coachName: coachNameMap[lvl]!,
          room: rooms[roomIdx % 4],
          time: timesMatin[lvl]!,
          dayIndex: d,
          dayLabel: days[d],
          durationMin: 45,
          description: descs[key]!,
          imageUrl: images[key]!,
          playlistTheme: playlists['${key}_matin']!,
          reservedBikes: _seedBikes(d * 100 + idx++),
        ));

        // Evening
        courses.add(SpinCourse(
          id: 'c_${d}_${key}_s',
          level: lvl,
          moment: CourseMoment.soir,
          coachId: coachMap[lvl]!,
          coachName: coachNameMap[lvl]!,
          room: rooms[(roomIdx + 2) % 4],
          time: timesSoir[lvl]!,
          dayIndex: d,
          dayLabel: days[d],
          durationMin: 45,
          description: descs[key]!,
          imageUrl: images[key]!,
          playlistTheme: playlists['${key}_soir']!,
          reservedBikes: _seedBikes(d * 200 + idx++),
        ));
      }
    }
  }

  List<int> _seedBikes(int seed) {
    final out = <int>[];
    for (int i = 1; i <= 20; i++) {
      if ((i * 17 + seed) % 5 == 0) out.add(i);
    }
    return out;
  }

  // ── PLAYLISTS ─────────────────────────────
  void _buildPlaylists() {
    playlists.addAll([
      Playlist(
        id: 'pl1',
        title: 'Pop Énergie — Débutant Matin',
        authorId: 'u1', authorName: 'Sara B.',
        level: CourseLevel.debutant,
        songs: [
          'Levitating — Dua Lipa',
          'Blinding Lights — The Weeknd',
          'Stay — Justin Bieber & The Kid Laroi',
          'Watermelon Sugar — Harry Styles',
          'Good 4 U — Olivia Rodrigo',
        ],
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        likes: 14,
        likedByUserIds: [],
      ),
      Playlist(
        id: 'pl2',
        title: 'House Vibes — Intermédiaire',
        authorId: 'u1', authorName: 'Mehdi K.',
        level: CourseLevel.intermediaire,
        songs: [
          'Titanium — David Guetta ft. Sia',
          'Animals — Martin Garrix',
          'Lean On — Major Lazer & MØ',
          'Faded — Alan Walker',
          'Clarity — Zedd ft. Foxes',
          'Without You — David Guetta',
        ],
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        likes: 31,
        likedByUserIds: [],
      ),
      Playlist(
        id: 'pl3',
        title: 'EDM Storm — Avancé Soir 🔥',
        authorId: 'u1', authorName: 'Yasmine O.',
        level: CourseLevel.avance,
        songs: [
          'Sandstorm — Darude',
          'Turn Down for What — DJ Snake & Lil Jon',
          'Scary Monsters & Nice Sprites — Skrillex',
          'Bangarang — Skrillex ft. Sirah',
          'Levels — Avicii',
          'Wake Me Up — Avicii',
          'Titanfall — Various Artists',
        ],
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        likes: 47,
        likedByUserIds: [],
      ),
      Playlist(
        id: 'pl4',
        title: 'Chill Groove Soir — Débutant',
        authorId: 'u1', authorName: 'Ines T.',
        level: CourseLevel.debutant,
        songs: [
          'Peaches — Justin Bieber',
          'Mood — 24kGoldn',
          'Heat Waves — Glass Animals',
          'As It Was — Harry Styles',
        ],
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        likes: 9,
        likedByUserIds: [],
      ),
    ]);
  }

  // ── DEMO USER ─────────────────────────────
  void _buildDemoUser() {
    final demo = AppUser(
      id: 'u1',
      name: 'Sara Benchikh',
      email: 'sara@spinmafia.com',
      password: '1234',
      level: 'Débutant',
      planId: 'pro',
      planExpiry: DateTime.now().add(const Duration(days: 22)),
      registeredAt: DateTime.now().subtract(const Duration(days: 45)),
    );
    users.add(demo);

    // seed a past booking for demo user
    bookings.add(Booking(
      id: 'bk_demo_old',
      courseId: 'c_0_debutant_m',
      courseTitle: 'Spinning Débutant',
      userId: 'demo',
      bikeNumber: 7,
      bookedAt: DateTime.now().subtract(const Duration(hours: 3)),
      dayLabel: 'Lundi',
      time: '07:00',
      room: 'Salle 1',
      level: CourseLevel.debutant,
      status: BookingStatus.completed,
    ));

    // welcome notification
    notifications.add(AppNotification(
      id: 'notif_welcome',
      title: 'Bienvenue chez Spin Mafia Studio ! 🎉',
      body: 'Votre compte est prêt. Réservez votre premier bike dès maintenant.',
      type: NotifType.welcome,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    ));
    notifications.add(AppNotification(
      id: 'notif_plan',
      title: 'Abonnement Pro activé ✅',
      body: 'Profitez de cours illimités dans les 4 salles jusqu\'au ${_fmtDate(demo.planExpiry!)}.',
      type: NotifType.planExpiry,
      createdAt: DateTime.now().subtract(const Duration(minutes: 50)),
    ));
  }

  String _fmtDate(DateTime d) => '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';

  // ══ PUBLIC ACTIONS ═════════════════════════

  // Auth
  AppUser? login(String email, String password) {
    try {
      final u = users.firstWhere(
        (u) => u.email.toLowerCase() == email.toLowerCase() && u.password == password);
      currentUser = u;
      return u;
    } catch (_) { return null; }
  }

  bool register(String name, String email, String password, String level) {
    if (users.any((u) => u.email.toLowerCase() == email.toLowerCase())) return false;
    final u = AppUser(
      id: 'u_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim().toLowerCase(),
      password: password,
      level: level,
      registeredAt: DateTime.now(),
    );
    users.add(u);
    currentUser = u;
    _addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Bienvenue ${name.split(' ').first} ! 🎉',
      body: 'Votre compte Spin Mafia Studio est actif. Réservez votre premier bike !',
      type: NotifType.welcome,
      createdAt: DateTime.now(),
    ));
    return true;
  }

  void logout() { currentUser = null; }

  // Booking
  /// Returns null on success, error message on failure
  String? bookBike(String courseId, int bikeNumber) {
    if (currentUser == null) return 'Non connecté';
    final course = _course(courseId);
    if (course == null) return 'Cours introuvable';
    if (!course.isBikeFree(bikeNumber)) return 'Ce bike est déjà réservé';
    if (course.isFull) return 'Cours complet';
    final alreadyBooked = bookings.any((b) =>
        b.courseId == courseId &&
        b.userId == currentUser!.id &&
        b.isActive);
    if (alreadyBooked) return 'Vous avez déjà réservé ce cours';

    course.reservedBikes.add(bikeNumber);
    final bk = Booking(
      id: 'bk_${DateTime.now().millisecondsSinceEpoch}',
      courseId: courseId,
      courseTitle: course.title,
      userId: currentUser!.id,
      bikeNumber: bikeNumber,
      bookedAt: DateTime.now(),
      dayLabel: course.dayLabel,
      time: course.time,
      room: course.room,
      level: course.level,
    );
    bookings.add(bk);

    _addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      title: '✅ Réservation confirmée',
      body: '${course.title} — ${course.dayLabel} à ${course.time} — Bike $bikeNumber — ${course.room}',
      type: NotifType.booking,
      createdAt: DateTime.now(),
    ));
    return null;
  }

  /// Returns true if cancelled successfully
  bool cancelBooking(String bookingId) {
    final bk = _booking(bookingId);
    if (bk == null || !bk.canCancel) return false;
    bk.status = BookingStatus.cancelled;
    final course = _course(bk.courseId);
    course?.reservedBikes.remove(bk.bikeNumber);
    _addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      title: '❌ Réservation annulée',
      body: '${bk.courseTitle} — ${bk.dayLabel} à ${bk.time} — Bike ${bk.bikeNumber}',
      type: NotifType.cancellation,
      createdAt: DateTime.now(),
    ));
    return true;
  }

  // Subscription
  void subscribePlan(String planId) {
    currentUser?.planId = planId;
    currentUser?.planExpiry = DateTime.now().add(const Duration(days: 30));
    final plan = plans.firstWhere((p) => p.id == planId, orElse: () => plans[0]);
    _addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      title: '💳 Abonnement ${plan.name} activé',
      body: 'Votre abonnement est valable 30 jours. Bonne pratique !',
      type: NotifType.planExpiry,
      createdAt: DateTime.now(),
    ));
  }

  // Playlists
  void addPlaylist(String title, CourseLevel level, List<String> songs) {
    if (currentUser == null) return;
    playlists.insert(0, Playlist(
      id: 'pl_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      authorId: currentUser!.id,
      authorName: currentUser!.name,
      level: level,
      songs: songs,
      createdAt: DateTime.now(),
    ));
    _addNotification(AppNotification(
      id: 'n_${DateTime.now().millisecondsSinceEpoch}',
      title: '🎵 Playlist publiée',
      body: '"$title" est maintenant visible par la communauté.',
      type: NotifType.playlist,
      createdAt: DateTime.now(),
    ));
  }

  void toggleLikePlaylist(String playlistId) {
    if (currentUser == null) return;
    final pl = playlists.firstWhere((p) => p.id == playlistId, orElse: () => throw Exception());
    final uid = currentUser!.id;
    if (pl.isLikedBy(uid)) {
      pl.likedByUserIds.remove(uid);
      pl.likes--;
      currentUser!.likedPlaylists.remove(playlistId);
    } else {
      pl.likedByUserIds.add(uid);
      pl.likes++;
      currentUser!.likedPlaylists.add(playlistId);
    }
  }

  // Notifications
  void markAllNotificationsRead() {
    for (final n in notifications) { n.isRead = true; }
  }

  void _addNotification(AppNotification n) => notifications.insert(0, n);

  // ══ QUERIES ════════════════════════════════

  List<SpinCourse> coursesForDay(int dayIndex) =>
    courses.where((c) => c.dayIndex == dayIndex).toList()
      ..sort((a, b) => a.time.compareTo(b.time));

  List<Booking> get myActiveBookings => bookings
    .where((b) => b.userId == currentUser?.id && b.isActive)
    .toList()
    ..sort((a, b) => b.bookedAt.compareTo(a.bookedAt));

  List<Booking> get myAllBookings => bookings
    .where((b) => b.userId == currentUser?.id)
    .toList()
    ..sort((a, b) => b.bookedAt.compareTo(a.bookedAt));

  int get unreadNotifCount => notifications.where((n) => !n.isRead).length;

  Coach? coachById(String id) {
    try { return coaches.firstWhere((c) => c.id == id); } catch (_) { return null; }
  }

  Plan? planById(String id) {
    try { return plans.firstWhere((p) => p.id == id); } catch (_) { return null; }
  }

  SpinCourse? _course(String id) {
    try { return courses.firstWhere((c) => c.id == id); } catch (_) { return null; }
  }

  Booking? _booking(String id) {
    try { return bookings.firstWhere((b) => b.id == id); } catch (_) { return null; }
  }

  bool userHasBookedCourse(String courseId) =>
    bookings.any((b) => b.courseId == courseId && b.userId == currentUser?.id && b.isActive);

  Booking? getActiveBookingForCourse(String courseId) {
    try {
      return bookings.firstWhere(
        (b) => b.courseId == courseId && b.userId == currentUser?.id && b.isActive);
    } catch (_) { return null; }
  }
}
