// File: lib/ptm13/views/audio_player_tab.dart
// View MVVM untuk tab Audio Player menggunakan Clean Design System

import 'package:flutter/material.dart';
import '../theme/media_design_system.dart';
import '../viewmodels/audio_player_viewmodel.dart';
import '../widgets/media_controls_bar.dart';
import '../widgets/media_playlist_tile.dart';
import '../widgets/media_surface_card.dart';

class AudioPlayerTab extends StatelessWidget {
  final AudioPlayerViewModel viewModel;

  const AudioPlayerTab({
    super.key,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final track = viewModel.currentTrack;

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            MediaDesignSystem.spaceLg,
            MediaDesignSystem.spaceMd,
            MediaDesignSystem.spaceLg,
            MediaDesignSystem.spaceXxl + 8,
          ),
          children: [
            if (viewModel.errorMessage != null) ...[
              MediaErrorBanner(
                message: viewModel.errorMessage!,
                onRetry: viewModel.retry,
              ),
              const SizedBox(height: MediaDesignSystem.spaceMd),
            ],

            // =================================================================
            // 1. NOW PLAYING CARD
            // =================================================================
            MediaSurfaceCard(
              padding: const EdgeInsets.all(MediaDesignSystem.spaceXl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header status & badge sumber
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      MediaStatusPill(
                        label: viewModel.statusLabel,
                        accentColor: viewModel.errorMessage != null
                            ? MediaDesignSystem.danger
                            : MediaDesignSystem.audioAccent,
                        backgroundColor: viewModel.errorMessage != null
                            ? MediaDesignSystem.dangerSoft
                            : MediaDesignSystem.audioAccentSoft,
                        showPulseDot: viewModel.isPlaying,
                        icon: viewModel.isPlaying
                            ? null
                            : Icons.audiotrack_rounded,
                      ),
                      if (track != null)
                        MediaSourceBadge(
                          label: track.sourceBadgeLabel,
                          isLocalAsset: track.isLocalAsset,
                        ),
                    ],
                  ),
                  const SizedBox(height: MediaDesignSystem.spaceXl),

                  // Artwork visual bersih + info track
                  Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: viewModel.isPlaying
                                ? const [
                                    MediaDesignSystem.audioAccent,
                                    Color(0xFF6366F1),
                                  ]
                                : const [
                                    MediaDesignSystem.audioAccentSoft,
                                    Color(0xFFE0E7FF),
                                  ],
                          ),
                          borderRadius:
                              BorderRadius.circular(MediaDesignSystem.radiusLg),
                          border: Border.all(
                            color: MediaDesignSystem.audioAccentBorder,
                          ),
                        ),
                        child: Icon(
                          viewModel.isPlaying
                              ? Icons.graphic_eq_rounded
                              : Icons.headphones_rounded,
                          size: 34,
                          color: viewModel.isPlaying
                              ? Colors.white
                              : MediaDesignSystem.audioAccent,
                        ),
                      ),
                      const SizedBox(width: MediaDesignSystem.spaceLg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              track?.title ?? 'Belum ada audio',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: MediaDesignSystem.displayTitle.copyWith(
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              track?.artistOrChannel ?? '-',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: MediaDesignSystem.body.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (track != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                track.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: MediaDesignSystem.caption,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: MediaDesignSystem.spaceXl),

                  // Seekbar + waktu tabular
                  MediaTimeSlider(
                    position: viewModel.position,
                    duration: viewModel.duration,
                    activeColor: MediaDesignSystem.audioAccent,
                    onSeek: viewModel.seek,
                  ),
                  const SizedBox(height: MediaDesignSystem.spaceMd),

                  // Kontrol utama pemutaran
                  MediaPlaybackControls(
                    isPlaying: viewModel.isPlaying,
                    isLoading: viewModel.isLoading,
                    accentColor: MediaDesignSystem.audioAccent,
                    onPlayPause: viewModel.togglePlayPause,
                    onSkipBackward: viewModel.skipBackward,
                    onSkipForward: viewModel.skipForward,
                    onPrevious:
                        viewModel.hasPrevious ? viewModel.previousTrack : null,
                    onNext: viewModel.hasNext ? viewModel.nextTrack : null,
                  ),
                  const SizedBox(height: MediaDesignSystem.spaceLg),

                  const Divider(height: 1, color: MediaDesignSystem.border),
                  const SizedBox(height: MediaDesignSystem.spaceMd),

                  // Bar utilitas: Speed, Loop, Stop, Mute
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: MediaDesignSystem.spaceSm,
                    runSpacing: MediaDesignSystem.spaceSm,
                    children: [
                      MediaUtilityChipButton(
                        label: '${viewModel.playbackSpeed}x',
                        icon: Icons.speed_rounded,
                        isActive: viewModel.playbackSpeed != 1.0,
                        activeColor: MediaDesignSystem.audioAccent,
                        activeBackground: MediaDesignSystem.audioAccentSoft,
                        onTap: viewModel.cyclePlaybackSpeed,
                      ),
                      MediaUtilityChipButton(
                        label: viewModel.isLooping ? 'Ulang: Aktif' : 'Ulang',
                        icon: Icons.repeat_rounded,
                        isActive: viewModel.isLooping,
                        activeColor: MediaDesignSystem.audioAccent,
                        activeBackground: MediaDesignSystem.audioAccentSoft,
                        onTap: viewModel.toggleLoop,
                      ),
                      MediaUtilityChipButton(
                        label: 'Stop',
                        icon: Icons.stop_rounded,
                        isActive: false,
                        activeColor: MediaDesignSystem.audioAccent,
                        activeBackground: MediaDesignSystem.audioAccentSoft,
                        onTap: viewModel.stop,
                      ),
                      MediaUtilityChipButton(
                        label: viewModel.isMuted ? 'Bisu' : 'Suara',
                        icon: viewModel.isMuted
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                        isActive: viewModel.isMuted,
                        activeColor: MediaDesignSystem.warning,
                        activeBackground: MediaDesignSystem.warningSoft,
                        onTap: viewModel.toggleMute,
                      ),
                    ],
                  ),
                  const SizedBox(height: MediaDesignSystem.spaceSm),

                  // Kontrol Volume halus
                  Row(
                    children: [
                      IconButton(
                        tooltip: viewModel.isMuted ? 'Aktifkan Suara' : 'Bisukan',
                        onPressed: viewModel.toggleMute,
                        icon: Icon(
                          viewModel.isMuted
                              ? Icons.volume_off_rounded
                              : viewModel.volume < 0.5
                                  ? Icons.volume_down_rounded
                                  : Icons.volume_up_rounded,
                          size: 20,
                          color: MediaDesignSystem.inkSecondary,
                        ),
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 3,
                            activeTrackColor: MediaDesignSystem.audioAccent,
                            inactiveTrackColor: MediaDesignSystem.border,
                            thumbColor: MediaDesignSystem.audioAccent,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 5.5,
                            ),
                          ),
                          child: Slider(
                            value: viewModel.volume,
                            min: 0.0,
                            max: 1.0,
                            onChanged: viewModel.setVolume,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 38,
                        child: Text(
                          '${(viewModel.volume * 100).round()}%',
                          textAlign: TextAlign.right,
                          style: MediaDesignSystem.monoTime,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: MediaDesignSystem.spaceXl),

            // =================================================================
            // 2. DAFTAR PLAYLIST AUDIO
            // =================================================================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Putar Audio',
                  style: MediaDesignSystem.sectionTitle,
                ),
                Text(
                  '${viewModel.playlist.length} item',
                  style: MediaDesignSystem.caption,
                ),
              ],
            ),
            const SizedBox(height: MediaDesignSystem.spaceSm),

            ...List.generate(viewModel.playlist.length, (index) {
              final item = viewModel.playlist[index];
              final isSelected = index == viewModel.currentIndex;
              return Padding(
                padding: const EdgeInsets.only(bottom: MediaDesignSystem.spaceSm),
                child: MediaPlaylistTile(
                  item: item,
                  isSelected: isSelected,
                  isPlaying: isSelected && viewModel.isPlaying,
                  accentColor: MediaDesignSystem.audioAccent,
                  accentSoftColor: MediaDesignSystem.audioAccentSoft,
                  onTap: () => viewModel.selectTrack(index, autoPlay: true),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
