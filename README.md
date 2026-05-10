# 🚴 SPIN MAFIA STUDIO — Application Flutter complète

Application mobile de gestion d'un studio de spinning.
**Zéro base de données** — toutes les données sont gérées en mémoire (List, Map, variables).

---

## 📦 Structure complète

```
lib/
├── main.dart
├── theme/
│   └── app_theme.dart          ← Couleurs violet/turquoise/orange
├── models/
│   └── models.dart             ← 7 modèles de données
├── data/
│   └── app_data.dart           ← Singleton en mémoire (no DB)
├── widgets/
│   └── shared_widgets.dart     ← Composants réutilisables
└── screens/
    ├── splash_screen.dart      ← Intro animée
    ├── login_screen.dart       ← Connexion + Inscription
    ├── main_shell.dart         ← Navigation 4 onglets
    ├── home_screen.dart        ← Accueil avec stats & bookings
    ├── planning_screen.dart    ← Planning semaine matin/soir
    ├── booking_screen.dart     ← Grille bikes 1→20
    ├── playlist_screen.dart    ← Playlists communauté
    ├── profile_screen.dart     ← Profil utilisateur
    ├── payment_screen.dart     ← Abonnement simulé
    ├── notifications_screen.dart
    ├── my_bookings_screen.dart ← Historique complet
    ├── coach_detail_screen.dart
    └── settings_screen.dart
```

---

## 🚀 Lancer l'app

```bash
flutter pub get
flutter run
```

## 🔐 Compte démo
- **Email :** sara@spinmafia.com
- **Mot de passe :** 1234

---

## ✨ Fonctionnalités

| Fonctionnalité | Détail |
|---|---|
| **Inscription** | Nom, email, password ×2, niveau |
| **Connexion** | Email + password, compte démo |
| **Planning** | 7 jours, filtre Matin🌅/Soir🌙 |
| **3 niveaux** | Débutant 🟢 / Intermédiaire 🟡 / Avancé 🔴 |
| **3 coachs** | Profil complet + certifications |
| **4 salles** | Salle 1 à Salle 4 |
| **Réservation bike** | Grille 20 bikes numérotés |
| **Annulation** | Possible dans les 5 premières minutes |
| **Playlists** | Consulter + proposer + liker |
| **Paiement** | 3 plans simulés + reçu |
| **Notifications** | In-app (booking, annulation, bienvenue…) |
| **Paramètres** | Modifier profil + préférences notif |
| **Historique** | Toutes les réservations (actives + passées) |

---

## 🎨 Couleurs
- **Violet** `#6C63FF` — Couleur principale
- **Turquoise** `#43E6C5` — Accent secondaire
- **Orange doux** `#FFB347` — Accent tertiaire
- **Fond** `#F4F6FB` — Gris très clair
