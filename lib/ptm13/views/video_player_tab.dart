// File: lib/ptm13/views/video_player_tab.dart
// View MVVM untuk tab Video Player dengan Cinema Viewport & Clean Design System

import 'package:flutter/material.dart';
import '../theme/media_design_system.dart';
import '../viewmodels/video_player_viewmodel.dart';
import '../widgets/media_controls_bar.dart';
import '../widgets/media_playlist_tile.dart';
import '../widgets/media_surface_card.dart';
import 'video_fullscreen_page.dart';

class VideoPlayerTab extends StatelessWidget {
  final VideoPlayerViewModel viewModel;

  const VideoPlayerTab({
    super.key,
    required this.viewModel,
  });

  void _openFullscreen(BuildContext context) {
    if (!viewModel.isInitialized) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VideoFullscreenPage(viewModel: viewModel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final video = viewModel.currentVideo;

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
            // 1. CINEMA VIDEO VIEWPORT (Clean Rounded 16:9 / Dynamic Ratio)
            // =================================================================
            ClipRRect(
              borderRadius: BorderRadius.circular(MediaDesignSystem.radiusLg),
              child: Container(
                color: MediaDesignSystem.cinemaCanvas,
                child: AspectRatio(
                  aspectRatio: viewModel.isInitialized
                      ? viewModel.aspectRatio.clamp(0.75, 2.2)
                      : (16 / 9),
                  child: _buildViewportContent(context),
                ),
              ),
            ),

            const SizedBox(height: MediaDesignSystem.spaceMd),

            // =================================================================
            // 2. KARTU METADATA & KONTROL VIDEO
            // =================================================================
            MediaSurfaceCard(
              padding: const EdgeInsets.all(MediaDesignSystem.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      MediaStatusPill(
                        label: viewModel.statusLabel,
                        accentColor: viewModel.errorMessage != null
                            ? MediaDesignSystem.danger
                            : MediaDesignSystem.videoAccent,
                        backgroundColor: viewModel.errorMessage != null
                            ? MediaDesignSystem.dangerSoft
                            : MediaDesignSystem.videoAccentSoft,
                        showPulseDot: viewModel.isPlaying,
                        icon: viewModel.isPlaying
                            ? null
                            : Icons.videocam_outlined,
                      ),
                      if (video != null)
                        MediaSourceBadge(
                          label: video.sourceBadgeLabel,
                          isLocalAsset: video.isLocalAsset,
                        ),
                    ],
                  ),
                  const SizedBox(height: MediaDesignSystem.spaceMd),

                  Text(
                    video?.title ?? 'Belum ada video',
                    style: MediaDesignSystem.displayTitle.copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    video?.subtitle ?? '-',
                    style: MediaDesignSystem.body,
                  ),
                  const SizedBox(height: MediaDesignSystem.spaceMd),

                  // Seekbar di bawah video agar mudah diakses satu tangan
                  MediaTimeSlider(
                    position: viewModel.position,
                    duration: viewModel.duration,
                    activeColor: MediaDesignSystem.videoAccent,
                    onSeek: viewModel.seek,
                  ),
                  const SizedBox(height: MediaDesignSystem.spaceSm),

                  // Kontrol utama video
                  MediaPlaybackControls(
                    isPlaying: viewModel.isPlaying,
                    isLoading: viewModel.isLoading || viewModel.isBuffering,
                    accentColor: MediaDesignSystem.videoAccent,
                    onPlayPause: viewModel.togglePlayPause,
                    onSkipBackward: viewModel.skipBackward,
                    onSkipForward: viewModel.skipForward,
                    onPrevious: viewModel.hasMultipleVideos
                        ? viewModel.previousVideo
                        : null,
                    onNext: viewModel.hasMultipleVideos
                        ? viewModel.nextVideo
                        : null,
                  ),
                  const SizedBox(height: MediaDesignSystem.spaceMd),

                  const Divider(height: 1, color: MediaDesignSystem.border),
                  const SizedBox(height: MediaDesignSystem.spaceMd),

                  // Utilitas cepat: Speed, Loop, Mute, Fullscreen
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: MediaDesignSystem.spaceSm,
                    runSpacing: MediaDesignSystem.spaceSm,
                    children: [
                      MediaUtilityChipButton(
                        label: '${viewModel.playbackSpeed}x',
                        icon: Icons.speed_rounded,
                        isActive: viewModel.playbackSpeed != 1.0,
                        activeColor: MediaDesignSystem.videoAccent,
                        activeBackground: MediaDesignSystem.videoAccentSoft,
                        onTap: viewModel.cyclePlaybackSpeed,
                      ),
                      MediaUtilityChipButton(
                        label: viewModel.isLooping ? 'Ulang: Aktif' : 'Ulang',
                        icon: Icons.repeat_rounded,
                        isActive: viewModel.isLooping,
                        activeColor: MediaDesignSystem.videoAccent,
                        activeBackground: MediaDesignSystem.videoAccentSoft,
                        onTap: viewModel.toggleLoop,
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
                      MediaUtilityChipButton(
                        label: 'Layar Penuh',
                        icon: Icons.fullscreen_rounded,
                        isActive: false,
                        activeColor: MediaDesignSystem.videoAccent,
                        activeBackground: MediaDesignSystem.videoAccentSoft,
                        onTap: () => _openFullscreen(context),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: MediaDesignSystem.spaceXl),

            // =================================================================
            // 3. DAFTAR PLAYLIST VIDEO
            // =================================================================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Putar Video',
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
                  accentColor: MediaDesignSystem.videoAccent,
                  accentSoftColor: MediaDesignSystem.videoAccentSoft,
                  onTap: () => viewModel.selectVideo(index, autoPlay: true),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildViewportContent(BuildContext context) {
    if (viewModel.isLoading || !viewModel.isInitialized) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (viewModel.errorMessage != null) ...[
              const Icon(
                Icons.broken_image_outlined,
                color: Colors.white54,
                size: 40,
              ),
              const SizedBox(height: 8),
              const Text(
                'Video tidak dapat dimuat',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ] else ...[
              const CircularProgressIndicator(
                color: MediaDesignSystem.videoAccent,
                strokeWidth: 2.5,
              ),
              const SizedBox(height: 10),
              const Text(
                'Menyiapkan video...',
                style: TextStyle(color: Colors.white70, fontSize: 12.5),
              ),
            ],
          ],
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: viewModel.toggleControlsVisibility,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: 100 * viewModel.aspectRatio,
                height: 100,
                child: viewModel.buildVideoSurface(),
              ),
            ),
          ),

          if (viewModel.isBuffering)
            const CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2.5,
            ),

          // Overlay kontrol ringan di atas viewport
          IgnorePointer(
            ignoring: !viewModel.showControls,
            child: AnimatedOpacity(
              opacity: viewModel.showControls ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 180),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x66090D16),
                      Color(0x40090D16),
                      Color(0xAA090D16),
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Material(
                        color: MediaDesignSystem.videoAccent.withValues(alpha: 0.9),
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: viewModel.togglePlayPause,
                          child: SizedBox(
                            width: 54,
                            height: 54,
                            child: Icon(
                              viewModel.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 8,
                      bottom: 6,
                      child: IconButton(
                        tooltip: 'Layar Penuh',
                        onPressed: () => _openFullscreen(context),
                        icon: const Icon(
                          Icons.fullscreen_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      bottom: 14,
                      child: Text(
                        '${MediaDesignSystem.formatDuration(viewModel.position)} / '
                        '${MediaDesignSystem.formatDuration(viewModel.duration)}',
                        style: MediaDesignSystem.monoTimeLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
