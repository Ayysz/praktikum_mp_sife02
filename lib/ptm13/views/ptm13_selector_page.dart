// File: lib/ptm13/views/ptm13_selector_page.dart
// Halaman pemilih modul Pertemuan 13: Media Player (Audio/Video) atau Open-Source Maps

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import '../theme/media_design_system.dart';
import '../viewmodels/audio_player_viewmodel.dart';
import '../viewmodels/map_viewmodel.dart';
import '../viewmodels/video_player_viewmodel.dart';
import '../widgets/media_surface_card.dart';
import 'maps_page.dart';
import 'media_player_page.dart';

class Ptm13SelectorPage extends StatelessWidget {
  final AudioPlayerViewModel? audioViewModel;
  final VideoPlayerViewModel? videoViewModel;
  final MapViewModel? mapViewModel;
  final TileProvider? mapTileProvider;

  const Ptm13SelectorPage({
    super.key,
    this.audioViewModel,
    this.videoViewModel,
    this.mapViewModel,
    this.mapTileProvider,
  });

  void _openMediaPlayer(BuildContext context, {int initialTabIndex = 0}) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MediaPlayerPage(
          initialTabIndex: initialTabIndex,
          audioViewModel: audioViewModel,
          videoViewModel: videoViewModel,
        ),
      ),
    );
  }

  void _openMaps(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MapsPage(
          mapViewModel: mapViewModel,
          tileProvider: mapTileProvider,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MediaDesignSystem.canvas,
      appBar: AppBar(
        backgroundColor: MediaDesignSystem.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: MediaDesignSystem.border),
        ),
        title: Row(
          children: [
            const Flexible(
              child: Text(
                'Pertemuan 13',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: MediaDesignSystem.inkPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: MediaDesignSystem.audioAccentSoft,
                borderRadius: BorderRadius.circular(MediaDesignSystem.radiusSm),
              ),
              child: const Text(
                'MVVM',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: MediaDesignSystem.audioAccent,
                ),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          MediaDesignSystem.spaceLg,
          MediaDesignSystem.spaceXl,
          MediaDesignSystem.spaceLg,
          MediaDesignSystem.spaceXxl,
        ),
        children: [
          // Header pengantar
          const MediaStatusPill(
            label: 'Pilih Tampilan Modul',
            accentColor: MediaDesignSystem.inkSecondary,
            backgroundColor: MediaDesignSystem.surfaceSubtle,
            icon: Icons.grid_view_rounded,
          ),
          const SizedBox(height: MediaDesignSystem.spaceMd),
          const Text(
            'Mau menampilkan fitur yang mana?',
            style: MediaDesignSystem.displayTitle,
          ),
          const SizedBox(height: 6),
          const Text(
            'Pilih Media Player untuk memutar Audio & Video, atau Open-Source Maps untuk menjelajahi peta interaktif OpenStreetMap.',
            style: MediaDesignSystem.body,
          ),
          const SizedBox(height: MediaDesignSystem.spaceXl),

          // ===================================================================
          // KARTU 1: MEDIA PLAYER (AUDIO & VIDEO)
          // ===================================================================
          _FeatureChoiceCard(
            title: 'Media Player (Audio & Video)',
            subtitle:
                'Pemutar audio MP3 & video MP4 lokal (offline-first) serta dukungan streaming URL kustom, kontrol kecepatan, loop, dan layar penuh.',
            icon: Icons.play_circle_fill_rounded,
            accentColor: MediaDesignSystem.audioAccent,
            accentSoft: MediaDesignSystem.audioAccentSoft,
            accentBorder: MediaDesignSystem.audioAccentBorder,
            tags: const ['Audio MP3', 'Video MP4', 'Fullscreen'],
            onCardTap: () => _openMediaPlayer(context, initialTabIndex: 0),
            footerActions: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () =>
                        _openMediaPlayer(context, initialTabIndex: 0),
                    style: FilledButton.styleFrom(
                      backgroundColor: MediaDesignSystem.audioAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(MediaDesignSystem.radiusMd),
                      ),
                    ),
                    icon: const Icon(Icons.headphones_rounded, size: 18),
                    label: const Text(
                      'Buka Audio',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: MediaDesignSystem.spaceSm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _openMediaPlayer(context, initialTabIndex: 1),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: MediaDesignSystem.videoAccent,
                      side: const BorderSide(
                        color: MediaDesignSystem.videoAccentBorder,
                        width: 1.4,
                      ),
                      backgroundColor: MediaDesignSystem.videoAccentSoft,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(MediaDesignSystem.radiusMd),
                      ),
                    ),
                    icon: const Icon(Icons.smart_display_rounded, size: 18),
                    label: const Text(
                      'Buka Video',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: MediaDesignSystem.spaceLg),

          // ===================================================================
          // KARTU 2: OPEN-SOURCE MAPS
          // ===================================================================
          _FeatureChoiceCard(
            title: 'Open-Source Maps',
            subtitle:
                'Peta interaktif OpenStreetMap tanpa API key dengan 3 gaya peta, GPS Lokasi Saya, pencarian alamat Nominatim, pin kustom, dan ukur jarak.',
            icon: Icons.map_rounded,
            accentColor: MediaDesignSystem.mapAccent,
            accentSoft: MediaDesignSystem.mapAccentSoft,
            accentBorder: MediaDesignSystem.mapAccentBorder,
            tags: const ['OpenStreetMap', 'GPS', 'Pin Kustom'],
            onCardTap: () => _openMaps(context),
            footerActions: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _openMaps(context),
                style: FilledButton.styleFrom(
                  backgroundColor: MediaDesignSystem.mapAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(MediaDesignSystem.radiusMd),
                  ),
                ),
                icon: const Icon(Icons.explore_rounded, size: 18),
                label: const Text(
                  'Buka Open-Source Maps',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureChoiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color accentSoft;
  final Color accentBorder;
  final List<String> tags;
  final VoidCallback onCardTap;
  final Widget footerActions;

  const _FeatureChoiceCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.accentSoft,
    required this.accentBorder,
    required this.tags,
    required this.onCardTap,
    required this.footerActions,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: MediaDesignSystem.surface,
      borderRadius: BorderRadius.circular(MediaDesignSystem.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(MediaDesignSystem.radiusLg),
        onTap: onCardTap,
        child: Container(
          padding: const EdgeInsets.all(MediaDesignSystem.spaceXl),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(MediaDesignSystem.radiusLg),
            border: Border.all(color: MediaDesignSystem.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: accentSoft,
                      borderRadius:
                          BorderRadius.circular(MediaDesignSystem.radiusMd),
                      border: Border.all(color: accentBorder),
                    ),
                    child: Icon(icon, color: accentColor, size: 28),
                  ),
                  const SizedBox(width: MediaDesignSystem.spaceMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: MediaDesignSystem.displayTitle.copyWith(
                            fontSize: 16.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: tags
                              .map(
                                (tag) => Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: accentSoft,
                                    borderRadius: BorderRadius.circular(
                                      MediaDesignSystem.radiusSm,
                                    ),
                                  ),
                                  child: Text(
                                    tag,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: accentColor,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: MediaDesignSystem.inkMuted,
                  ),
                ],
              ),
              const SizedBox(height: MediaDesignSystem.spaceMd),
              Text(subtitle, style: MediaDesignSystem.body),
              const SizedBox(height: MediaDesignSystem.spaceLg),
              footerActions,
            ],
          ),
        ),
      ),
    );
  }
}
