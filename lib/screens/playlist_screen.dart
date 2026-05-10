
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../data/app_data.dart';
import '../models/models.dart';
import '../widgets/shared_widgets.dart';

class PlaylistScreen extends StatefulWidget {
  const PlaylistScreen({super.key});
  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  final _data = AppData();
  String _filter = 'Tous';

  List<Playlist> get _filtered {
    List<Playlist> list = List.from(_data.playlists);
    if (_filter == 'Débutant')      list = list.where((p) => p.level == CourseLevel.debutant).toList();
    if (_filter == 'Intermédiaire') list = list.where((p) => p.level == CourseLevel.intermediaire).toList();
    if (_filter == 'Avancé')        list = list.where((p) => p.level == CourseLevel.avance).toList();
    if (_filter == 'Mes playlists') list = list.where((p) => p.authorId == _data.currentUser?.id).toList();
    return list;
  }

  void _openAddSheet() {
    final titleCtrl = TextEditingController();
    final songsCtrl = TextEditingController();
    CourseLevel level = CourseLevel.debutant;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setS) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 18),
          const Text('Proposer une playlist 🎵',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.textMain)),
          const SizedBox(height: 16),

          const Text('Titre', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          TextField(controller: titleCtrl,
              decoration: const InputDecoration(hintText: 'Ex: Pop Morning Vibes')),
          const SizedBox(height: 14),

          const Text('Niveau', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 8),
          Row(children: CourseLevel.values.map((l) {
            final sel = level == l;
            return Expanded(child: GestureDetector(
              onTap: () => setS(() => level = l),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: EdgeInsets.only(right: l != CourseLevel.avance ? 8 : 0),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: sel ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: sel ? AppColors.primary : AppColors.border),
                ),
                child: Text(l.label, textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                        color: sel ? Colors.white : AppColors.textSub)),
              ),
            ));
          }).toList()),
          const SizedBox(height: 14),

          const Text('Chansons (une par ligne)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 6),
          TextField(
            controller: songsCtrl, maxLines: 5,
            decoration: const InputDecoration(
              hintText: 'Levitating — Dua Lipa\nBlinding Lights — The Weeknd\n...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 18),
          GradientButton(
            label: 'Publier la playlist',
            icon: Icons.music_note,
            onTap: () {
              if (titleCtrl.text.trim().isEmpty) {
                showSnack(ctx, 'Ajoutez un titre', error: true); return;
              }
              final songs = songsCtrl.text.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
              if (songs.isEmpty) {
                showSnack(ctx, 'Ajoutez au moins une chanson', error: true); return;
              }
              _data.addPlaylist(titleCtrl.text.trim(), level, songs);
              Navigator.pop(ctx);
              setState(() {});
              showSnack(context, '🎵 Playlist publiée !');
            },
          ),
        ]),
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Playlists', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textMain)),
                Text('${_data.playlists.length} playlists · communauté',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSub)),
              ]),
              GestureDetector(
                onTap: _openAddSheet,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(gradient: AppColors.primaryGrad, borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))]),
                  child: const Icon(Icons.add, color: Colors.white, size: 22),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),

          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: ['Tous', 'Débutant', 'Intermédiaire', 'Avancé', 'Mes playlists']
                .map((f) {
                  final active = _filter == f;
                  return GestureDetector(
                    onTap: () => setState(() => _filter = f),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: active ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: active ? AppColors.primary : AppColors.border),
                      ),
                      child: Text(f, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                          color: active ? Colors.white : AppColors.textSub)),
                    ),
                  );
                }).toList(),
            ),
          ),
          const SizedBox(height: 10),

          // List
          Expanded(
            child: _filtered.isEmpty
                ? EmptyState(
                    emoji: '🎵',
                    message: _filter == 'Mes playlists' ? 'Vous n\'avez pas encore de playlist' : 'Aucune playlist',
                    subMessage: _filter == 'Mes playlists' ? 'Appuyez sur + pour en créer une !' : null,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) => _PlaylistCard(
                      playlist: _filtered[i],
                      currentUserId: _data.currentUser?.id ?? '',
                      onLike: () {
                        _data.toggleLikePlaylist(_filtered[i].id);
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

class _PlaylistCard extends StatefulWidget {
  final Playlist playlist;
  final String currentUserId;
  final VoidCallback onLike;
  const _PlaylistCard({required this.playlist, required this.currentUserId, required this.onLike});
  @override
  State<_PlaylistCard> createState() => _PlaylistCardState();
}

class _PlaylistCardState extends State<_PlaylistCard> {
  bool _expanded = false;

  Color get _lc {
    switch (widget.playlist.level) {
      case CourseLevel.debutant:      return AppColors.success;
      case CourseLevel.intermediaire: return const Color(0xFF06B6D4);
      case CourseLevel.avance:        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pl = widget.playlist;
    final liked = pl.isLikedBy(widget.currentUserId);
    final isOwn = pl.authorId == widget.currentUserId;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isOwn ? AppColors.primary.withOpacity(0.3) : AppColors.border),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(children: [
        // Top color bar
        Container(height: 4, decoration: BoxDecoration(
            color: _lc, borderRadius: const BorderRadius.vertical(top: Radius.circular(16)))),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(color: _lc.withOpacity(0.1), borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _lc.withOpacity(0.3))),
                child: Center(child: Text('🎵', style: TextStyle(fontSize: 22))),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(pl.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.textMain)),
                const SizedBox(height: 4),
                Row(children: [
                  if (isOwn)
                    Container(margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                        child: const Text('Ma playlist', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.primary))),
                  LevelBadge(level: pl.level, small: true),
                ]),
                const SizedBox(height: 3),
                Text('par ${pl.authorName} · ${pl.songs.length} titres',
                    style: const TextStyle(fontSize: 11, color: AppColors.textSub)),
              ])),
              Column(children: [
                // Like button
                GestureDetector(
                  onTap: widget.onLike,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: liked ? Colors.red.withOpacity(0.1) : AppColors.bg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: liked ? Colors.red.withOpacity(0.3) : AppColors.border),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(liked ? Icons.favorite : Icons.favorite_border,
                          color: liked ? Colors.red : AppColors.textSub, size: 16),
                      const SizedBox(width: 4),
                      Text('${pl.likes}', style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600,
                          color: liked ? Colors.red : AppColors.textSub)),
                    ]),
                  ),
                ),
                const SizedBox(height: 8),
                // Expand
                GestureDetector(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border)),
                    child: Text(_expanded ? '▲ Fermer' : '▼ Voir',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary)),
                  ),
                ),
              ]),
            ]),

            // Expanded song list
            if (_expanded) ...[
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 10),
              ...pl.songs.asMap().entries.map((e) => Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(10)),
                child: Row(children: [
                  Container(
                    width: 26, height: 26,
                    decoration: BoxDecoration(color: _lc.withOpacity(0.15), shape: BoxShape.circle),
                    child: Center(child: Text('${e.key + 1}',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: _lc))),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(e.value,
                      style: const TextStyle(fontSize: 13, color: AppColors.textMain, fontWeight: FontWeight.w500))),
                  const Icon(Icons.music_note, size: 14, color: AppColors.textSub),
                ]),
              )),
            ],
          ]),
        ),
      ]),
    );
  }
}
